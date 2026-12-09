require 'rails_helper'

RSpec.describe CategoryPayment, type: :model do
  it 'prevents duplicate category-payment pairs' do
    user = create(:user)
    cat = create(:category, author: user)
    payment = create(:payment, author: user)

    create(:category_payment, category: cat, payment: payment) if FactoryBot.factories.registered?(:category_payment)
    CategoryPayment.find_or_create_by!(category: cat, payment: payment)

    duplicate = CategoryPayment.new(category: cat, payment: payment)
    expect(duplicate).not_to be_valid
  end
end
