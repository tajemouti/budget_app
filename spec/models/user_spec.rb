require 'rails_helper'

RSpec.describe User, type: :model do
  it 'is valid with valid attributes' do
    expect(build(:user)).to be_valid
  end

  it 'validates name presence' do
    user = build(:user, name: '')
    expect(user).not_to be_valid
  end

  it 'validates supported currencies and locales' do
    expect(build(:user, currency: 'BTC')).not_to be_valid
    expect(build(:user, locale: 'de')).not_to be_valid
    expect(build(:user, currency: 'MAD', locale: 'fr')).to be_valid
  end

  it 'returns the right currency symbol' do
    expect(build(:user, currency: 'EUR').currency_symbol).to eq('€')
    expect(build(:user, currency: 'MAD').currency_symbol).to eq('MAD ')
  end
end
