class DemoSessionsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:create]

  def create
    demo_user = User.find_by(email: User::DEMO_EMAIL) || seed_demo_user!
    sign_in(demo_user)
    session[:locale] ||= demo_user.locale
    redirect_to dashboard_path, notice: t('flash.demo_signed_in')
  end

  private

  def seed_demo_user!
    Rails.application.load_seed
    User.find_by!(email: User::DEMO_EMAIL)
  end
end
