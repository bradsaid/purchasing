class RemoveVendorFromProductPrices < ActiveRecord::Migration[7.1]
  def change
    # Only remove if the column exists; don't assume a foreign key exists
    if column_exists?(:product_prices, :vendor_id)
      remove_reference :product_prices, :vendor, index: true, foreign_key: false
    end
  end
end
