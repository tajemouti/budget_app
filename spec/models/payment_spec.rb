require 'rails_helper'

RSpec.describe Payment, type: :model do
  let(:user) { create(:user) }

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build(:payment, author: user)).to be_valid
    end

    it 'requires name and positive amount' do
      expect(build(:payment, author: user, name: '')).not_to be_valid
      expect(build(:payment, author: user, amount: 0)).not_to be_valid
      expect(build(:payment, author: user, amount: -5)).not_to be_valid
    end

    it 'defaults occurred_at on create' do
      payment = create(:payment, author: user, occurred_at: nil)
      expect(payment.occurred_at).to be_present
    end
  end

  describe '.to_csv' do
    it 'generates RFC-compliant CSV with headers and rows' do
      cat = create(:category, author: user, name: 'Dining')
      tx = create(:payment, author: user, name: 'Bistro', amount: 42.50, transaction_type: :expense, notes: 'Lunch')
      tx.categories << cat

      csv = described_class.to_csv([tx])
      expect(csv).to include('Date,Name,Type,Amount,Categories,Notes')
      expect(csv).to include('Bistro,expense,42.50,Dining,Lunch')
    end
  end
end
