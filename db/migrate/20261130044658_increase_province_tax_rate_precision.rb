class IncreaseProvinceTaxRatePrecision < ActiveRecord::Migration[8.1]
  def change
    change_column :provinces, :gst_rate,
                  :decimal, precision: 6, scale: 3

    change_column :provinces, :pst_rate,
                  :decimal, precision: 6, scale: 3

    change_column :provinces, :hst_rate,
                  :decimal, precision: 6, scale: 3
  end
end
