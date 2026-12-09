class CategoryPayment < ApplicationRecord
  belongs_to :category
  belongs_to :payment

  validates :payment_id, uniqueness: { scope: :category_id }
end
