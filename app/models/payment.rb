require 'csv'

class Payment < ApplicationRecord
  belongs_to :author, class_name: 'User', inverse_of: :payments
  has_many :category_payments, dependent: :destroy
  has_many :categories, through: :category_payments

  enum :transaction_type, { expense: 0, income: 1 }, default: :expense

  before_validation :set_default_occurred_at, on: :create

  validates :name, presence: true, length: { maximum: 120 }
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :occurred_at, presence: true
  validates :transaction_type, presence: true

  scope :recent, -> { order(occurred_at: :desc, created_at: :desc) }
  scope :in_month, lambda { |date = Date.current|
    where(occurred_at: date.beginning_of_month.beginning_of_day..date.end_of_month.end_of_day)
  }
  scope :search_query, lambda { |q|
    next all if q.blank?

    sanitized = "%#{sanitize_sql_like(q.strip)}%"
    where('payments.name ILIKE :q OR payments.notes ILIKE :q', q: sanitized)
  }
  scope :by_category, lambda { |category_id|
    next all if category_id.blank?

    joins(:category_payments).where(category_payments: { category_id: category_id }).distinct
  }
  scope :by_type, lambda { |type|
    next all unless %w[expense income].include?(type.to_s)

    where(transaction_type: transaction_types[type.to_s])
  }
  scope :date_from, ->(from_date) do
    next all if from_date.blank?

    parsed = Date.parse(from_date.to_s)
    where('payments.occurred_at >= ?', parsed.beginning_of_day)
  rescue ArgumentError
    all
  end
  scope :date_to, ->(to_date) do
    next all if to_date.blank?

    parsed = Date.parse(to_date.to_s)
    where('payments.occurred_at <= ?', parsed.end_of_day)
  rescue ArgumentError
    all
  end

  def self.to_csv(records)
    CSV.generate(headers: true) do |csv|
      csv << %w[Date Name Type Amount Categories Notes]
      records.each do |payment|
        csv << [
          payment.occurred_at.strftime('%Y-%m-%d'),
          payment.name,
          payment.transaction_type,
          format('%.2f', payment.amount),
          payment.categories.map(&:name).join(' | '),
          payment.notes.to_s
        ]
      end
    end
  end

  private

  def set_default_occurred_at
    self.occurred_at ||= Time.current
  end
end
