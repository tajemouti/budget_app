require 'rails_helper'

RSpec.describe 'Transactions CSV Export', type: :request do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:dining) { create(:category, author: user, name: 'Dining') }
  let(:travel) { create(:category, author: user, name: 'Travel') }

  before do
    sign_in user
    tx1 = create(:payment, author: user, name: 'Bistro Paris', amount: 120.00, transaction_type: :expense)
    tx1.categories << dining
    tx2 = create(:payment, author: user, name: 'Airline Ticket', amount: 450.00, transaction_type: :expense)
    tx2.categories << travel
    create(:payment, author: other_user, name: 'Other User Secret', amount: 5000.00)
  end

  it 'exports filtered transactions as CSV with proper headers and isolation' do
    get transactions_path(format: :csv, category_id: dining.id)

    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq('text/csv')
    expect(response.body).to include('Date,Name,Type,Amount,Categories,Notes')
    expect(response.body).to include('Bistro Paris,expense,120.00,Dining')
    expect(response.body).not_to include('Airline Ticket')
    expect(response.body).not_to include('Other User Secret')
  end
end
