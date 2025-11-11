class UpdateProductPricesForeignKey < ActiveRecord::Migration[7.0]
  def change
    # Remove the existing foreign key
    remove_foreign_key :product_prices, :products, name: "fk_rails_e7ec0c97a3"

    # Add the foreign key with ON DELETE CASCADE
    add_foreign_key :product_prices, :products, on_delete: :cascade
  end
end