class PreferencesController < ApplicationController
  skip_before_action :authenticate_user!, only: [:update_locale]

  def update_locale
    locale = params[:locale].to_s
    if User::SUPPORTED_LOCALES.include?(locale)
      session[:locale] = locale
      current_user&.update(locale: locale)
    end
    redirect_back(fallback_location: user_signed_in? ? dashboard_path : unauthenticated_root_path)
  end

  def update_currency
    currency = params[:currency].to_s.upcase
    current_user.update(currency: currency) if User::SUPPORTED_CURRENCIES.include?(currency)
    redirect_back(fallback_location: dashboard_path,
                  notice: t('flash.currency_updated', currency: current_user.currency))
  end
end
