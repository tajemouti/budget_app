require 'rails_helper'

RSpec.describe 'Dashboard, Preferences & AI Insights', type: :request do
  let(:user) { create(:user) }

  before do
    sign_in user
    cat = create(:category, author: user, name: 'Dining', monthly_budget: 200)
    tx = create(:payment, author: user, name: 'Bistro', amount: 250, transaction_type: :expense)
    tx.categories << cat
    create(:payment, author: user, name: 'Salary', amount: 4000, transaction_type: :income)
  end

  it 'renders the executive dashboard and AI coach Turbo Frame' do
    get dashboard_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include('Executive Overview')
    expect(response.body).to include('ai_coach_panel')

    post ai_insights_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include('ai_coach_panel')
    expect(response.body).to include('Financial Engine')
  end

  it 'switches locale to French and currency to EUR' do
    patch update_locale_path, params: { locale: 'fr' }
    expect(user.reload.locale).to eq('fr')

    patch update_currency_path, params: { currency: 'EUR' }
    expect(user.reload.currency).to eq('EUR')

    get dashboard_path
    expect(response.body).to include('Vue Exécutive')
    expect(response.body).to include('€')
  end
end
