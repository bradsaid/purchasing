class ProductsController < ApplicationController
  # Bypass CSRF protection for update_quantities in development mode (handy for bulk post without Turbo)
  skip_forgery_protection only: :update_quantities, if: -> { Rails.env.development? }

  def index
    @columns  = %w[position name sysco bek jakes gordon quantity]
    @products = Product.order(:position, :id).includes(:product_prices)

    if params[:sort] == "best_vendor"
      vendor_order = %w[sysco bek jakes gordon]
      cutoff = 24.hours.ago

      @products = @products.to_a.sort_by do |product|
        recent = product.product_prices.select { |pp| pp.recent?(cutoff) && pp.positive_price? }
        latest_by_vendor = recent.group_by { |pp| pp.vendor_name.downcase }.transform_values { |arr|
          arr.max_by { |pp| (pp.updated_at || pp.created_at || Time.at(0)) }
        }
        best_pp = latest_by_vendor.values.compact.min_by { |pp| pp.price_value || BigDecimal("Infinity") }
        best_vendor = best_pp&.vendor_name&.downcase
        vendor_order.index(best_vendor) || vendor_order.size
      end
    end
  end

  def show
    @product = Product.find_by(id: params[:id])
    if @product
      render :show
    else
      redirect_to products_path, alert: "Product not found."
    end
  end

  def new
    @product = Product.new
  end

  def create
    @product = Product.new(product_params)
    if @product.save
      redirect_to products_path, notice: "Product '#{@product.name}' created successfully."
    else
      flash.now[:alert] = "Failed to create product: #{@product.errors.full_messages.join(', ')}"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    product = Product.find_by(id: params[:id])
    if product
      product_name = product.name
      product.destroy
      redirect_to products_path, notice: "Product '#{product_name}' deleted successfully."
    else
      redirect_to products_path, alert: "Product not found."
    end
  end

  # === Unified updater ===
  # - Bulk submit ("Update All"): updates all rows/fields present
  # - Row submit ("Update" per row): updates only that row, all fields on that row
  #
  # Params shape from the single form:
  # params[:products] = {
  #   "123" => { "quantity"=>"2", "sysco"=>"A1", "bek"=>"", "jakes"=>"", "gordon"=>"" },
  #   "124" => { ... }
  # }
  # Optional: params[:row_id] => "123" (only update that row)
  # Optional: params[:bulk]   => "1"   (explicit bulk submit)
  def update_quantities
    Rails.logger.debug "Received params: #{params.inspect}"

    # Permit the whole nested products payload, then convert to a hash
    rows = case params[:products]
          when ActionController::Parameters
            params.require(:products).permit!.to_h
          else
            (params[:products] || {})
          end

    return redirect_to(products_path, alert: "No changes submitted.") if rows.blank?

    target_ids =
      if params[:row_id].present?
        [params[:row_id].to_s]
      else
        rows.keys
      end

    updated = 0
    skipped = 0
    errors  = 0

    target_ids.each do |pid|
      attrs    = rows[pid] || {}
      product  = Product.find_by(id: pid)
      unless product
        skipped += 1
        next
      end

      # Only allow editable fields (defense-in-depth even after permit!)
      permitted = attrs.slice("quantity", "sysco", "bek", "jakes", "gordon")

      if permitted.key?("quantity")
        qraw = permitted["quantity"].to_s.strip
        permitted["quantity"] =
          if qraw.blank?
            nil
          else
            Integer(qraw) rescue (errors += 1; next)
          end
      end

      product.assign_attributes(permitted)
      if product.changed?
        product.save ? updated += 1 : errors += 1
      else
        skipped += 1
      end
    end

    scope_text = params[:row_id].present? ? "row" : "rows"
    msg = "Updated #{updated} #{scope_text}"
    msg << " (#{skipped} unchanged; #{errors} errors)" if skipped.positive? || errors.positive?
    redirect_to products_path, notice: msg
  end

  def reset_quantities
    count = Product.update_all(quantity: nil)
    redirect_to products_path, notice: "All #{count} product quantities reset to blank."
  end

  def import_sysco_csv
    unless params[:file].present?
      redirect_to products_path, alert: "Please choose a CSV file." and return
    end

    missing_cols = %w[price vendor_name] - ProductPrice.column_names
    if missing_cols.any?
      redirect_to products_path,
                  alert: "Import aborted: product_prices missing columns: #{missing_cols.join(', ')}" and return
    end

    file = params[:file]
    created = 0
    matched = 0
    skipped_no_price = 0
    skipped_no_product = 0
    rows_seen = 0

    require "csv"
    CSV.foreach(file.path, headers: false) do |row|
      next unless row.is_a?(Array) && row.first.to_s.strip == "P"
      rows_seen += 1

      supc           = row[1].to_s.strip
      case_price_raw = row[14].to_s.strip

      price_value = parse_price(case_price_raw)
      if price_value.nil? || price_value <= 0
        skipped_no_price += 1
        next
      end

      product = Product.find_by(sysco: supc)
      unless product
        skipped_no_product += 1
        next
      end

      matched += 1
      product.product_prices.create!(
        price:       price_value,
        vendor_name: "sysco"
      )
      created += 1
    end

    msg = "Sysco import: processed #{rows_seen} product lines, matched #{matched}, created #{created}."
    details = []
    details << "#{skipped_no_price} skipped invalid price" if skipped_no_price > 0
    details << "#{skipped_no_product} skipped no Product.sysco match" if skipped_no_product > 0
    msg << " (#{details.join('; ')})" if details.any?

    redirect_to products_path, notice: msg
  rescue => e
    redirect_to products_path, alert: "Import failed: #{e.class} – #{e.message}"
  end

  def import_bek_xlsx
    unless params[:file].present?
      redirect_to products_path, alert: "Please choose an XLSX file." and return
    end

    missing_cols = %w[price vendor_name] - ProductPrice.column_names
    if missing_cols.any?
      redirect_to products_path,
                  alert: "Import aborted: product_prices missing columns: #{missing_cols.join(', ')}" and return
    end

    file = params[:file]
    begin
      require "roo"
    rescue LoadError
      redirect_to products_path,
                  alert: "Please add `gem 'roo'` to your Gemfile and run bundle install." and return
    end

    xlsx = Roo::Spreadsheet.open(file.path)
    sheet = xlsx.sheet(0)

    headers = sheet.row(1).map { |h| h.to_s.strip }
    item_idx  = headers.index { |h| h =~ /\Aitem\s*(#|no|number)?\z/i } || headers.index { |h| h =~ /item/i }
    price_idx = headers.index { |h| h =~ /\Aprice\z/i } || headers.index { |h| h =~ /price/i }

    unless item_idx && price_idx
      redirect_to products_path,
                  alert: "BEK import aborted: couldn't find 'Item #' and 'Price' headers in row 1." and return
    end

    created = 0
    matched = 0
    skipped_no_price   = 0
    skipped_no_product = 0
    rows_seen = 0

    (2..sheet.last_row).each do |r|
      row = sheet.row(r)
      next if row.nil? || row.compact.empty?

      bek_item = row[item_idx].to_s.strip
      raw_price = row[price_idx].to_s.strip

      rows_seen += 1

      price_value = parse_price(raw_price)
      if price_value.nil? || price_value <= 0
        skipped_no_price += 1
        next
      end

      product = Product.find_by(bek: bek_item)
      unless product
        skipped_no_product += 1
        next
      end

      matched += 1
      product.product_prices.create!(
        price:       price_value,
        vendor_name: "bek"
      )
      created += 1
    end

    msg = "BEK import: processed #{rows_seen} rows, matched #{matched}, created #{created}."
    details = []
    details << "#{skipped_no_price} skipped invalid price" if skipped_no_price > 0
    details << "#{skipped_no_product} skipped no Product.bek match" if skipped_no_product > 0
    msg << " (#{details.join('; ')})" if details.any?

    redirect_to products_path, notice: msg
  rescue Roo::FileNotFound => e
    redirect_to products_path, alert: "Import failed: file not found – #{e.message}"
  rescue Roo::Excelx::FormatError => e
    redirect_to products_path, alert: "Import failed: XLSX format error – #{e.message}"
  rescue => e
    redirect_to products_path, alert: "Import failed: #{e.class} – #{e.message}"
  end

  def import_gordon_xlsx
    unless params[:file].present?
      redirect_to products_path, alert: "Please choose an XLSX file." and return
    end

    missing_cols = %w[price vendor_name] - ProductPrice.column_names
    if missing_cols.any?
      redirect_to products_path,
                  alert: "Import aborted: product_prices missing columns: #{missing_cols.join(', ')}" and return
    end

    file  = params[:file]
    xlsx  = Roo::Spreadsheet.open(file.path)
    sheet = xlsx.sheet(0)

    headers = sheet.row(1).map { |h| h.to_s.strip }
    item_idx =
      headers.index { |h| h =~ /\Aitem\s*number\z/i } ||
      headers.index { |h| h =~ /\Aitem\b/i }
    price_idx =
      headers.index { |h| h =~ /\Acase\s*price\z/i } ||
      headers.index { |h| h =~ /\bcase\b.*\bprice\b/i } ||
      headers.index { |h| h =~ /\bprice\b/i }

    unless item_idx && price_idx
      redirect_to products_path,
                  alert: "Gordon import aborted: couldn't find 'Item Number' and 'Case price' headers in row 1." and return
    end

    created = 0
    matched = 0
    skipped_no_price   = 0
    skipped_no_product = 0
    rows_seen = 0

    (2..sheet.last_row).each do |r|
      row = sheet.row(r)
      next if row.nil? || row.compact.empty?

      gordon_item = row[item_idx].to_s.strip
      raw_price   = row[price_idx].to_s.strip

      rows_seen += 1

      price_value = parse_price(raw_price)
      if price_value.nil? || price_value <= 0
        skipped_no_price += 1
        next
      end

      product = Product.find_by(gordon: gordon_item)
      unless product
        skipped_no_product += 1
        next
      end

      matched += 1
      product.product_prices.create!(
        price:       price_value,
        vendor_name: "gordon"
      )
      created += 1
    end

    msg = "Gordon import: processed #{rows_seen} rows, matched #{matched}, created #{created}."
    details = []
    details << "#{skipped_no_price} skipped invalid price" if skipped_no_price > 0
    details << "#{skipped_no_product} skipped no Product.gordon match" if skipped_no_product > 0
    msg << " (#{details.join('; ')})" if details.any?

    redirect_to products_path, notice: msg
  rescue Roo::FileNotFound => e
    redirect_to products_path, alert: "Import failed: file not found – #{e.message}"
  rescue Roo::Excelx::FormatError => e
    redirect_to products_path, alert: "Import failed: XLSX format error – #{e.message}"
  rescue => e
    redirect_to products_path, alert: "Import failed: #{e.class} – #{e.message}"
  end

  def import_jakes_xlsx
    unless params[:file].present?
      redirect_to products_path, alert: "Please choose an XLSX file." and return
    end

    missing_cols = %w[price vendor_name] - ProductPrice.column_names
    if missing_cols.any?
      redirect_to products_path,
                  alert: "Import aborted: product_prices missing columns: #{missing_cols.join(', ')}" and return
    end

    file  = params[:file]
    xlsx  = Roo::Spreadsheet.open(file.path)
    sheet = xlsx.sheet(0)

    headers = sheet.row(1).map { |h| h.to_s.strip }
    number_idx =
      headers.index { |h| h =~ /\Aproduct\s*number\z/i } ||
      headers.index { |h| h =~ /\Aprod(?:uct)?\s*#\z/i } ||
      headers.index { |h| h =~ /\Aitem\s*number\z/i }
    price_idx =
      headers.index { |h| h =~ /\Aproduct\s*price\z/i } ||
      headers.index { |h| h =~ /\Aprice\z/i }

    unless number_idx && price_idx
      redirect_to products_path,
                  alert: "Jakes import aborted: couldn't find 'Product Number' and 'Product Price' headers in row 1." and return
    end

    created = 0
    matched = 0
    skipped_no_price   = 0
    skipped_no_product = 0
    rows_seen = 0

    (2..sheet.last_row).each do |r|
      row = sheet.row(r)
      next if row.nil? || row.compact.empty?

      jakes_num = row[number_idx].to_s.strip
      raw_price = row[price_idx].to_s.strip

      rows_seen += 1

      price_value = parse_price(raw_price)
      if price_value.nil? || price_value <= 0
        skipped_no_price += 1
        next
      end

      product = Product.find_by(jakes: jakes_num)
      unless product
        skipped_no_product += 1
        next
      end

      matched += 1
      product.product_prices.create!(
        price:       price_value,
        vendor_name: "jakes"
      )
      created += 1
    end

    msg = "Jakes import: processed #{rows_seen} rows, matched #{matched}, created #{created}."
    details = []
    details << "#{skipped_no_price} skipped invalid price" if skipped_no_price > 0
    details << "#{skipped_no_product} skipped no Product.jakes match" if skipped_no_product > 0
    msg << " (#{details.join('; ')})" if details.any?

    redirect_to products_path, notice: msg
  rescue Roo::FileNotFound => e
    redirect_to products_path, alert: "Import failed: file not found – #{e.message}"
  rescue Roo::Excelx::FormatError => e
    redirect_to products_path, alert: "Import failed: XLSX format error – #{e.message}"
  rescue => e
    redirect_to products_path, alert: "Import failed: #{e.class} – #{e.message}"
  end

  private

  def parse_price(raw)
    s = raw.to_s.strip
    return nil if s.blank?
    if (m = s.match(/-?\d[\d,]*\.?\d*/))
      BigDecimal(m[0].delete(","))
    else
      nil
    end
  rescue
    nil
  end

  def product_params
    params.require(:product).permit(:name, :sysco, :bek, :jakes, :gordon, :position, :quantity)
  end

  def price_history_datasets(product)
    prices_by_vendor = product.product_prices.order(:updated_at).group_by { |p| p.vendor_name.downcase }
    Rails.logger.debug "Price history for product #{product.id}: #{prices_by_vendor.transform_values { |prices| prices.map { |p| { vendor: p.vendor_name, price: p.price_value, updated_at: p.updated_at } } }.inspect}"

    vendors = %w[sysco bek jakes gordon]
    datasets = vendors.map do |vendor|
      prices = prices_by_vendor[vendor] || []
      Rails.logger.debug "Prices for #{vendor}: #{prices.map { |p| { price: p.price_value, updated_at: p.updated_at } }.inspect}"
      dataset = {
        label: vendor.capitalize,
        data: prices.map do |p|
          if p.updated_at.nil? || p.price_value.nil? || !p.price_value.positive?
            Rails.logger.debug "Skipping price for #{vendor}: price_value=#{p.price_value}, updated_at=#{p.updated_at}"
            next
          end
          { x: p.updated_at.iso8601, y: p.price_value.to_f }
        end.compact,
        borderColor: vendor == 'sysco' ? '#007bff' : vendor == 'bek' ? '#28a745' : vendor == 'jakes' ? '#dc3545' : '#ffc107',
        backgroundColor: vendor == 'sysco' ? 'rgba(0, 123, 255, 0.1)' : vendor == 'bek' ? 'rgba(40, 167, 69, 0.1)' : vendor == 'jakes' ? 'rgba(220, 53, 69, 0.1)' : 'rgba(255, 193, 7, 0.1)',
        fill: true,
        tension: 0.4
      }
      Rails.logger.debug "Dataset for #{vendor}: #{dataset[:data].inspect}"
      dataset
    end.select { |dataset| dataset[:data].any? }
    Rails.logger.debug "Final datasets: #{datasets.inspect}"
    datasets
  end
  helper_method :price_history_datasets
end
