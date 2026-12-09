class User < ApplicationRecord
  DEMO_EMAIL = 'demo@aurelialedger.app'.freeze
  SUPPORTED_CURRENCIES = %w[USD EUR MAD CAD].freeze
  SUPPORTED_LOCALES = %w[en fr].freeze
  CURRENCY_SYMBOLS = {
    'USD' => '$',
    'EUR' => '€',
    'MAD' => 'MAD ',
    'CAD' => 'CA$'
  }.freeze

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :categories, dependent: :destroy, foreign_key: :author_id, inverse_of: :author
  has_many :payments, dependent: :destroy, foreign_key: :author_id, inverse_of: :author

  validates :name, presence: true, length: { maximum: 80 }
  validates :currency, inclusion: { in: SUPPORTED_CURRENCIES }
  validates :locale, inclusion: { in: SUPPORTED_LOCALES }

  def currency_symbol
    CURRENCY_SYMBOLS.fetch(currency, '$')
  end

  def demo_account?
    email == DEMO_EMAIL
  end
end
