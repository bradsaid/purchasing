class Product < ApplicationRecord
  has_many :product_prices, dependent: :destroy


  def best_price
    product_prices.minimum(:unit_price)
  end
end