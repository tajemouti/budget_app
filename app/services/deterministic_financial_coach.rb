class DeterministicFinancialCoach
  def initialize(user:, locale:, metrics:)
    @user = user
    @locale = locale.to_s == 'fr' ? 'fr' : 'en'
    @metrics = metrics
  end

  def call
    score = calculate_health_score
    {
      health_score: score,
      verdict: verdict_for(score),
      summary: summary_text,
      overspent_alerts: overspent_alerts,
      actionable_tips: actionable_tips,
      source: 'deterministic',
      generated_at: Time.current
    }
  end

  def verdict_for(score)
    if @locale == 'fr'
      return 'Excellente Discipline' if score >= 80
      return 'Trajectoire Équilibrée' if score >= 60

      'Ajustement Recommandé'
    else
      return 'Strong Wealth Discipline' if score >= 80
      return 'Balanced Trajectory' if score >= 60

      'Rebalancing Needed'
    end
  end

  private

  def calculate_health_score
    score = 55 + savings_rate_points + budget_discipline_points
    score += 5 if @metrics[:remaining_budget].to_f.positive?
    score.clamp(15, 98)
  end

  def savings_rate_points
    rate = @metrics[:savings_rate].to_f
    return 25 if rate >= 20.0
    return 15 if rate >= 10.0
    return 5 if rate.positive?
    return -15 if rate.negative?

    0
  end

  def budget_discipline_points
    exceeded = @metrics[:category_breakdown].count { |i| i[:status] == :exceeded }
    warning = @metrics[:category_breakdown].count { |i| i[:status] == :warning }
    bonus = exceeded.zero? && warning <= 1 ? 15 : 0
    bonus - (exceeded * 12) - (warning * 4)
  end

  def summary_text
    sym = @user.currency_symbol
    spent = format('%.2f', @metrics[:total_spent])
    income = format('%.2f', @metrics[:total_income])
    rate = @metrics[:savings_rate]
    util = @metrics[:overall_utilization]

    if @locale == 'fr'
      "Ce mois-ci, vos dépenses s'élèvent à #{sym}#{spent} face à #{sym}#{income} de revenus, " \
        "soit un taux d'épargne de #{rate}%. Vous avez utilisé #{util}% de votre enveloppe budgétaire globale."
    else
      "This month you have spent #{sym}#{spent} against #{sym}#{income} in recorded income, " \
        "yielding a #{rate}% net savings rate. Overall budget utilization currently stands at #{util}%."
    end
  end

  def overspent_alerts
    sym = @user.currency_symbol
    flagged = @metrics[:category_breakdown]
      .select { |i| i[:utilization] >= 80.0 }
      .sort_by { |i| -i[:utilization] }
      .first(3)

    flagged.map do |item|
      spent = format('%.2f', item[:spent])
      cap = format('%.2f', item[:category].monthly_budget)
      if @locale == 'fr'
        "#{item[:category].name} atteint #{item[:utilization]}% du plafond (#{sym}#{spent} / #{sym}#{cap})."
      else
        "#{item[:category].name} is at #{item[:utilization]}% of its monthly cap (#{sym}#{spent} / #{sym}#{cap})."
      end
    end
  end

  def actionable_tips
    sym = @user.currency_symbol
    income = @metrics[:total_income].to_f
    target_savings = (income * 0.20).round(2)
    top_over = @metrics[:category_breakdown].max_by { |i| i[:utilization] }
    target_rate = [@metrics[:savings_rate].round + 3, 25].max

    if @locale == 'fr'
      [french_cap_tip(sym, top_over), french_rule_tip(sym, income, target_savings), french_audit_tip(target_rate)]
    else
      [english_cap_tip(sym, top_over), english_rule_tip(sym, income, target_savings), english_audit_tip(target_rate)]
    end
  end

  def english_cap_tip(sym, top_over)
    unless top_over && top_over[:utilization] >= 80.0
      return 'All categories remain comfortably inside monthly caps — sweep surplus cash into reserves.'
    end

    excess = (top_over[:spent].to_f - top_over[:category].monthly_budget.to_f).round(2)
    if excess.positive?
      "Trim #{top_over[:category].name} by #{sym}#{format('%.2f', excess)} next cycle to restore cap compliance."
    else
      rem = format('%.2f', top_over[:remaining])
      "Monitor #{top_over[:category].name} closely — only #{sym}#{rem} remains in this monthly envelope."
    end
  end

  def english_rule_tip(sym, income, target_savings)
    unless income.positive?
      return 'Record your monthly income inflows to unlock accurate 50/30/20 savings rate tracking.'
    end

    "Under the 50/30/20 rule, direct at least #{sym}#{format('%.2f', target_savings)} " \
      '(20% of income) into savings or index investments.'
  end

  def english_audit_tip(target_rate)
    'Export your filtered ledger to CSV at month-end to audit recurring subscriptions ' \
      "and target a #{target_rate}% savings rate."
  end

  def french_cap_tip(sym, top_over)
    unless top_over && top_over[:utilization] >= 80.0
      return "Toutes vos catégories respectent leur plafond — transférez l'excédent vers votre épargne."
    end

    excess = (top_over[:spent].to_f - top_over[:category].monthly_budget.to_f).round(2)
    if excess.positive?
      "Réduisez #{top_over[:category].name} de #{sym}#{format('%.2f', excess)} " \
        'le mois prochain pour revenir sous votre plafond.'
    else
      rem = format('%.2f', top_over[:remaining])
      "Surveillez #{top_over[:category].name} : il ne reste que #{sym}#{rem} ce mois-ci."
    end
  end

  def french_rule_tip(sym, income, target_savings)
    return "Ajoutez vos revenus mensuels pour calculer votre taux d'épargne 50/30/20." unless income.positive?

    "Selon la règle 50/30/20, visez au moins #{sym}#{format('%.2f', target_savings)} " \
      "(20% de vos revenus) vers l'épargne ou l'investissement."
  end

  def french_audit_tip(target_rate)
    'Exportez votre grand livre en CSV en fin de mois pour auditer vos abonnements ' \
      "et viser #{target_rate}% d'épargne."
  end
end
