class Category < ApplicationRecord
  ICON_PRESETS = %w[
    home utensils car heart plane landmark
    shopping-bag briefcase bolt graduation-cap coffee film
  ].freeze

  COLOR_PRESETS = [
    '#B45309',
    '#15803D',
    '#1D4ED8',
    '#BE123C',
    '#7C3AED',
    '#0F766E',
    '#A16207',
    '#334155'
  ].freeze

  belongs_to :author, class_name: 'User', inverse_of: :categories
  has_many :category_payments, dependent: :destroy
  has_many :payments, through: :category_payments

  validates :name, presence: true, length: { maximum: 60 }
  validates :icon, presence: true
  validates :color_accent, presence: true, format: { with: /\A#[0-9A-Fa-f]{6}\z/ }
  validates :monthly_budget, presence: true, numericality: { greater_than_or_equal_to: 0 }

  scope :ordered, -> { order(:name) }

  def monthly_spent(month: Date.current)
    range = month.beginning_of_month.beginning_of_day..month.end_of_month.end_of_day
    payments.expense.where(occurred_at: range).sum(:amount).to_d
  end

  def utilization_percentage(spent_amount = nil)
    budget = monthly_budget.to_f
    return 0.0 if budget <= 0

    spent = spent_amount.nil? ? monthly_spent.to_f : spent_amount.to_f
    ((spent / budget) * 100.0).round(1)
  end

  def budget_status(spent_amount = nil)
    pct = utilization_percentage(spent_amount)
    return :exceeded if pct >= 100.0
    return :warning if pct >= 75.0

    :healthy
  end

  def remaining_budget(spent_amount = nil)
    spent = spent_amount.nil? ? monthly_spent.to_d : spent_amount.to_d
    monthly_budget.to_d - spent
  end

  def self.monthly_expense_totals_for(user, month: Date.current)
    range = month.beginning_of_month.beginning_of_day..month.end_of_month.end_of_day
    user.categories
      .left_outer_joins(:payments)
      .where(payments: { transaction_type: Payment.transaction_types[:expense], occurred_at: range })
      .group('categories.id')
      .sum('payments.amount')
  end

  def self.monthly_transaction_counts_for(user, month: Date.current)
    range = month.beginning_of_month.beginning_of_day..month.end_of_month.end_of_day
    user.categories
      .left_outer_joins(:payments)
      .where(payments: { occurred_at: range })
      .group('categories.id')
      .count('payments.id')
  end
end
