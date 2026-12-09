class DashboardMetricsService
  def initialize(user, month: Date.current)
    @user = user
    @month = month
  end

  def call
    categories = @user.categories.ordered.to_a
    expense_totals = Category.monthly_expense_totals_for(@user, month: @month)
    tx_counts = Category.monthly_transaction_counts_for(@user, month: @month)

    month_totals = @user.payments.in_month(@month).group(:transaction_type).sum(:amount)
    total_spent = (month_totals['expense'] || month_totals[0] || 0).to_d
    total_income = (month_totals['income'] || month_totals[1] || 0).to_d
    total_budget = categories.sum { |c| c.monthly_budget.to_d }

    breakdown = build_breakdown(categories, expense_totals, tx_counts)

    {
      month: @month,
      total_spent: total_spent,
      total_income: total_income,
      net_savings: total_income - total_spent,
      savings_rate: compute_savings_rate(total_income, total_spent),
      total_budget: total_budget,
      remaining_budget: total_budget - total_spent,
      overall_utilization: total_budget.positive? ? ((total_spent / total_budget) * 100).round(1).to_f : 0.0,
      most_active_category: find_most_active(breakdown),
      category_breakdown: breakdown,
      donut_chart: build_donut_data(breakdown),
      six_month_trend: build_six_month_trend
    }
  end

  private

  def build_breakdown(categories, expense_totals, tx_counts)
    categories.map do |category|
      spent = (expense_totals[category.id] || 0).to_d
      count = tx_counts[category.id] || 0
      {
        category: category,
        spent: spent,
        count: count,
        utilization: category.utilization_percentage(spent),
        status: category.budget_status(spent),
        remaining: category.remaining_budget(spent)
      }
    end
  end

  def compute_savings_rate(income, spent)
    return 0.0 unless income.positive?

    (((income - spent) / income) * 100.0).round(1).to_f
  end

  def find_most_active(breakdown)
    active = breakdown.select { |item| item[:count].positive? || item[:spent].positive? }
    return nil if active.empty?

    active.max_by { |item| [item[:count], item[:spent]] }
  end

  def build_donut_data(breakdown)
    spent_items = breakdown.select { |item| item[:spent].positive? }
    {
      labels: spent_items.map { |item| item[:category].name },
      values: spent_items.map { |item| item[:spent].to_f.round(2) },
      colors: spent_items.map { |item| item[:category].color_accent }
    }
  end

  def build_six_month_trend
    months = (0..5).map { |offset| (@month - offset.months).beginning_of_month }.reverse
    start_time = months.first.beginning_of_day
    end_time = @month.end_of_month.end_of_day

    rows = @user.payments
      .where(occurred_at: start_time..end_time)
      .group(Arel.sql("DATE_TRUNC('month', occurred_at)"), :transaction_type)
      .sum(:amount)

    indexed = Hash.new(0.0)
    rows.each do |(month_ts, tx_type), sum_amount|
      key_month = month_ts.to_date.beginning_of_month
      normalized_type = tx_type.is_a?(Integer) ? Payment.transaction_types.key(tx_type) : tx_type.to_s
      indexed[[key_month, normalized_type]] = sum_amount.to_f.round(2)
    end

    {
      labels: months.map { |m| I18n.l(m, format: '%b %Y') },
      income: months.map { |m| indexed[[m, 'income']] },
      expenses: months.map { |m| indexed[[m, 'expense']] }
    }
  end
end
