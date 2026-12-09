FactoryBot.define do
  factory :category do
    sequence(:name) { |n| "Category #{n}" }
    icon { 'utensils' }
    color_accent { '#B45309' }
    monthly_budget { 500.00 }
    association :author, factory: :user
  end
end
