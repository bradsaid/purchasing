class CreateVendors < ActiveRecord::Migration[8.0]
  def change
    create_table :vendors do |t|
      t.string :name
      t.string :code
      t.decimal :unit_price, precision: 10, scale: 2, null: false
      t.timestamps
    end
    add_index :vendors, :code, unique: true
  end
end
