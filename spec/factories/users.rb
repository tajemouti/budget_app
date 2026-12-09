FactoryBot.define do
  factory :user do
    name { 'Claire Moreau' }
    sequence(:email) { |n| "user#{n}@aurelialedger.app" }
    password { 'SecurePass123!' }
    password_confirmation { 'SecurePass123!' }
    currency { 'USD' }
    locale { 'en' }
  end
end
