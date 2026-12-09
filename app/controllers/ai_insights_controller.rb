class AiInsightsController < ApplicationController
  def create
    @metrics = DashboardMetricsService.new(current_user).call
    @coach_brief = AiFinancialCoachService.new(
      user: current_user,
      locale: I18n.locale.to_s,
      metrics: @metrics,
      allow_remote: true
    ).call

    render partial: 'dashboard/ai_coach_card', locals: { coach_brief: @coach_brief }
  end
end
