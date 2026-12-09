require 'rails_helper'

RSpec.describe AiFinancialCoachService do
  let(:user) { create(:user, currency: 'USD') }
  let!(:dining) { create(:category, author: user, name: 'Dining', monthly_budget: 300.00) }
  let!(:wellness) { create(:category, author: user, name: 'Wellness', monthly_budget: 200.00) }

  before do
    over_tx = create(:payment, author: user, name: 'Fine Bistro', amount: 360.00, transaction_type: :expense)
    over_tx.categories << dining
    ok_tx = create(:payment, author: user, name: 'Gym', amount: 80.00, transaction_type: :expense)
    ok_tx.categories << wellness
    create(:payment, author: user, name: 'Salary', amount: 5000.00, transaction_type: :income)
  end

  describe 'deterministic 50/30/20 fallback (English)' do
    it 'computes a complete structured brief when GEMINI_API_KEY is absent' do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with('GEMINI_API_KEY').and_return(nil)

      result = described_class.new(user: user, locale: 'en').call

      expect(result[:source]).to eq('deterministic')
      expect(result[:health_score]).to be_between(0, 100)
      expect(result[:verdict]).to be_present
      expect(result[:summary]).to include('$440.00').and include('$5000.00')
      expect(result[:overspent_alerts].first).to include('Dining')
      expect(result[:actionable_tips].size).to eq(3)
      expect(result[:actionable_tips].join(' ')).to include('50/30/20')
    end
  end

  describe 'deterministic 50/30/20 fallback (French)' do
    it 'returns localized French insights when locale is fr' do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with('GEMINI_API_KEY').and_return('')

      result = described_class.new(user: user, locale: 'fr').call

      expect(result[:source]).to eq('deterministic')
      expect(result[:health_score]).to be_between(0, 100)
      expect(result[:summary]).to include('Ce mois-ci')
      expect(result[:overspent_alerts].first).to include('Dining')
      expect(result[:actionable_tips].size).to eq(3)
      expect(result[:actionable_tips].join(' ')).to include('50/30/20')
    end
  end
end
