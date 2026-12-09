class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?
  around_action :switch_locale

  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found

  helper_method :current_currency

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: %i[name currency locale])
    devise_parameter_sanitizer.permit(:account_update, keys: %i[name currency locale])
  end

  def after_sign_in_path_for(_resource)
    dashboard_path
  end

  def after_sign_out_path_for(_resource_or_scope)
    unauthenticated_root_path
  end

  private

  def switch_locale(&)
    requested = session[:locale] || current_user&.locale || I18n.default_locale
    locale = User::SUPPORTED_LOCALES.include?(requested.to_s) ? requested.to_sym : I18n.default_locale
    I18n.with_locale(locale, &)
  end

  def current_currency
    current_user&.currency || 'USD'
  end

  def render_not_found
    head :not_found
  end
end
