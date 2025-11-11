class ProductPrice < ApplicationRecord
  belongs_to :product


  PRICE_CANDIDATES    = %w[unit_price price cost amount UnitPrice Price Cost Amount].freeze
  CURRENCY_CANDIDATES = %w[currency Currency curr Curr].freeze

  def price_value
    PRICE_CANDIDATES.each do |col|
      next unless has_attribute?(col)
      raw = self[col]
      next if raw.blank?
      return BigDecimal(raw.to_s)            if raw.is_a?(Numeric)
      return BigDecimal(raw.gsub(/[^\d\.\-]/, "")) rescue nil if raw.is_a?(String)
      return BigDecimal(raw.to_s) rescue nil
    end
    nil
  end

  def currency_code
    CURRENCY_CANDIDATES.each { |col| return self[col] if has_attribute?(col) && self[col].present? }
    "USD"
  end

  def positive_price?
    (v = price_value).present? && v > 0
  end

  def recent?(threshold = 24.hours.ago)
    ts = if self.class.column_names.include?("updated_at") && updated_at.present?
      updated_at
    elsif self.class.column_names.include?("created_at") && created_at.present?
      created_at
    else
      nil
    end
    ts && ts >= threshold
  end

end
