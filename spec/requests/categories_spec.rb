require 'rails_helper'

RSpec.describe 'Categories', type: :request do
  let(:user) { create(:user) }

  before { sign_in user }

  it 'lists, creates, updates, and deletes categories for the signed-in user' do
    get categories_path
    expect(response).to have_http_status(:ok)

    post categories_path, params: {
      category: { name: 'Fine Dining', icon: 'utensils', color_accent: '#B45309', monthly_budget: 600 }
    }
    expect(response).to redirect_to(categories_path)
    category = user.categories.find_by!(name: 'Fine Dining')

    patch category_path(category), params: { category: { monthly_budget: 750 } }
    expect(response).to redirect_to(category_path(category))
    expect(category.reload.monthly_budget).to eq(750)

    delete category_path(category)
    expect(response).to redirect_to(categories_path)
    expect(user.categories.exists?(category.id)).to be(false)
  end
end
