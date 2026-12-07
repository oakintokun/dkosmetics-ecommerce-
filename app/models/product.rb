class Product < ApplicationRecord
  has_many :product_tags, dependent: :destroy
  has_many :tags, through: :product_tags

  belongs_to :category

  has_one_attached :image

  validates :name, presence: true
  validates :description, presence: true

  validates :price, presence: true,
                    numericality: { greater_than: 0 }

  validates :stock_quantity, presence: true,
                             numericality: {
                               only_integer: true,
                               greater_than_or_equal_to: 0
                             }

  validates :sale_price,
            numericality: {
              greater_than: 0,
              less_than: :price
            },
            allow_nil: true

  scope :on_sale, -> {
    where("products.sale_price > 0 AND products.sale_price < products.price")
  }

  scope :new_arrivals, -> {
    where(created_at: 3.days.ago..Time.current)
  }

  scope :recently_updated, -> {
    where(updated_at: 3.days.ago..Time.current)
      .where("products.created_at < ?", 3.days.ago)
  }

  def on_sale?
    sale_price.present? && price.present? &&
      sale_price.positive? && sale_price < price
  end

  def effective_price
    on_sale? ? sale_price : price
  end

  def self.ransackable_attributes(auth_object = nil)
    %w[id name description price sale_price stock_quantity
       category_id created_at updated_at]
  end

  def self.ransackable_associations(auth_object = nil)
    %w[category]
  end
end
