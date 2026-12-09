require 'rails_helper'

RSpec.describe 'Category Payments', type: :request do
  let(:user) { create(:user) }
  let(:category) { create(:category, author: user, name: 'Groceries') }

  before { sign_in user }

  it 'creates a transaction nested under a category' do
    get new_category_payment_path(category)
    expect(response).to have_http_status(:ok)

    expect do
      post category_payments_path(category), params: {
        payment: {
          name: 'Organic Market',
          amount: 84.25,
          transaction_type: 'expense',
          occurred_at: Time.current,
          category_ids: [category.id]
        }
      }
    end.to change(user.payments, :count).by(1)

    expect(response).to redirect_to(category_path(category))
  end
end
