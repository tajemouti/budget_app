class DashboardController < ApplicationController
  def index
    @metrics = DashboardMetricsService.new(current_user).call
    @recent_transactions = current_user.payments.includes(:categories).recent.limit(6)
    @coach_brief = AiFinancialCoachService.new(
      user: current_user,
      locale: I18n.locale.to_s,
      metrics: @metrics,
      allow_remote: false
    ).call
  end
end
