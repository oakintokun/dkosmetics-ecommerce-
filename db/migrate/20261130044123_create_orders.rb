class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :customer, null: false, foreign_key: true

      t.string :street_address, null: false
      t.string :city, null: false
      t.string :postal_code, null: false
      t.string :province_name, null: false

      t.decimal :subtotal, precision: 12, scale: 2, null: false
      t.decimal :gst, precision: 12, scale: 2, default: 0, null: false
      t.decimal :pst, precision: 12, scale: 2, default: 0, null: false
      t.decimal :hst, precision: 12, scale: 2, default: 0, null: false
      t.decimal :grand_total, precision: 12, scale: 2, null: false

      t.string :status, default: "unpaid", null: false

      t.timestamps
    end
  end
end
