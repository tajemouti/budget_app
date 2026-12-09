require 'rails_helper'

RSpec.describe 'Splash & Demo Session', type: :request do
  describe 'GET /' do
    it 'renders the landing page for guests with a Try Live Demo Account CTA' do
      get unauthenticated_root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include('Aurelia Ledger')
      expect(response.body).to include('Try Live Demo Account')
    end
  end

  describe 'POST /demo_session' do
    it 'signs in the demo user and redirects to the dashboard' do
      post demo_session_path
      expect(response).to redirect_to(dashboard_path)
      follow_redirect!
      expect(response).to have_http_status(:ok)
      expect(response.body).to include('Executive Overview')
    end
  end
end
