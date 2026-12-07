class FixProvinceTaxRateScale < ActiveRecord::Migration[8.1]
  def up
    [ :gst_rate, :pst_rate, :hst_rate ].each do |column|
      change_column :provinces, column, :decimal,
                    precision: 6, scale: 3,
                    default: 0, null: false
    end
  end

  def down
    [ :gst_rate, :pst_rate, :hst_rate ].each do |column|
      change_column :provinces, column, :decimal,
                    precision: 5, scale: 2,
                    default: 0, null: false
    end
  end
end
