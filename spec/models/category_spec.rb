require 'rails_helper'

RSpec.describe Category, type: :model do
  let(:user) { create(:user) }

  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build(:category, author: user)).to be_valid
    end

    it 'requires name, icon, valid hex color, and non-negative monthly_budget' do
      expect(build(:category, author: user, name: '')).not_to be_valid
      expect(build(:category, author: user, icon: '')).not_to be_valid
      expect(build(:category, author: user, color_accent: 'gold')).not_to be_valid
      expect(build(:category, author: user, monthly_budget: -10)).not_to be_valid
    end
  end

  describe 'budget utilization math' do
    let(:category) { create(:category, author: user, monthly_budget: 400.00) }

    it 'computes healthy (<75%), warning (75-99%), and exceeded (>=100%) statuses' do
      expect(category.utilization_percentage(200)).to eq(50.0)
      expect(category.budget_status(200)).to eq(:healthy)

      expect(category.utilization_percentage(320)).to eq(80.0)
      expect(category.budget_status(320)).to eq(:warning)

      expect(category.utilization_percentage(440)).to eq(110.0)
      expect(category.budget_status(440)).to eq(:exceeded)
      expect(category.remaining_budget(440)).to eq(-40.0)
    end

    it 'counts only current-month expenses in monthly_spent' do
      expense_now = create(:payment, author: user, amount: 120.50, transaction_type: :expense,
                                     occurred_at: Time.current)
      income_now = create(:payment, author: user, amount: 500.00, transaction_type: :income, occurred_at: Time.current)
      old_expense = create(:payment, author: user, amount: 90.00, transaction_type: :expense, occurred_at: 2.months.ago)

      category.payments << [expense_now, income_now, old_expense]
      expect(category.monthly_spent).to eq(120.50)
    end
  end
end
