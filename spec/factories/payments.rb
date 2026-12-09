FactoryBot.define do
  factory :payment do
    sequence(:name) { |n| "Merchant #{n}" }
    amount { 75.50 }
    transaction_type { :expense }
    occurred_at { Time.current }
    notes { 'Sample ledger entry' }
    association :author, factory: :user
  end
end
