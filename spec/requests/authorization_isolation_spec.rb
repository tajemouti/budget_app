require 'rails_helper'

RSpec.describe 'Cross-User Authorization Isolation', type: :request do
  let(:user_a) { create(:user) }
  let(:user_b) { create(:user) }
  let!(:category_b) { create(:category, author: user_b, name: 'User B Vault') }
  let!(:payment_b) { create(:payment, author: user_b, name: 'User B Secret Wire', amount: 999.00) }

  before { sign_in user_a }

  it 'prevents User A from viewing, editing, or deleting User B categories' do
    get category_path(category_b)
    expect(response).to have_http_status(:not_found)

    get edit_category_path(category_b)
    expect(response).to have_http_status(:not_found)

    patch category_path(category_b), params: { category: { name: 'Hacked' } }
    expect(response).to have_http_status(:not_found)
    expect(category_b.reload.name).to eq('User B Vault')

    delete category_path(category_b)
    expect(response).to have_http_status(:not_found)
    expect(Category.exists?(category_b.id)).to be(true)
  end

  it 'prevents User A from editing, deleting, or seeing User B transactions' do
    get transactions_path
    expect(response).to have_http_status(:ok)
    expect(response.body).not_to include('User B Secret Wire')

    get edit_transaction_path(payment_b)
    expect(response).to have_http_status(:not_found)

    patch transaction_path(payment_b), params: { payment: { name: 'Tampered' } }
    expect(response).to have_http_status(:not_found)
    expect(payment_b.reload.name).to eq('User B Secret Wire')

    delete transaction_path(payment_b)
    expect(response).to have_http_status(:not_found)
    expect(Payment.exists?(payment_b.id)).to be(true)
  end

  it 'prevents User A from attaching User B category_ids to their own transaction' do
    post transactions_path, params: {
      payment: {
        name: 'My Coffee',
        amount: 6.50,
        transaction_type: 'expense',
        occurred_at: Time.current,
        category_ids: [category_b.id]
      }
    }
    expect(response).to redirect_to(transactions_path)
    created = user_a.payments.find_by!(name: 'My Coffee')
    expect(created.category_ids).to be_empty
  end
end
