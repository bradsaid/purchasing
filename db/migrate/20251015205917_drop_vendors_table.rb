class DropVendorsTable < ActiveRecord::Migration[7.1]
  def up
    drop_table :vendors, if_exists: true
  end

  def down
    create_table :vendors do |t|
      t.string :name
      t.string :code
      t.timestamps
    end
  end
end
