class Order < ApplicationRecord
  belongs_to :customer
  has_many :order_items, dependent: :destroy

  validates :street_address, :city,
            :postal_code, :province_name,
            presence: true

  validates :subtotal, :gst, :pst, :hst, :grand_total,
            numericality: { greater_than_or_equal_to: 0 }

  validates :status,
            inclusion: { in: %w[unpaid paid shipped] }
end
