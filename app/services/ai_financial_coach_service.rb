require 'net/http'
require 'uri'
require 'json'

class AiFinancialCoachService
  GEMINI_BASE_URL = 'https://generativelanguage.googleapis.com/v1beta/models'.freeze
  OPEN_TIMEOUT = 5
  READ_TIMEOUT = 12

  def initialize(user:, locale: 'en', metrics: nil, allow_remote: true)
    @user = user
    @locale = locale.to_s == 'fr' ? 'fr' : 'en'
    @metrics = metrics || DashboardMetricsService.new(user).call
    @allow_remote = allow_remote
    @fallback = DeterministicFinancialCoach.new(user: @user, locale: @locale, metrics: @metrics)
  end

  def call
    if @allow_remote && api_key.present?
      remote_brief = fetch_gemini_brief
      return remote_brief if remote_brief
    end

    @fallback.call
  end

  private

  def api_key
    ENV['GEMINI_API_KEY'].to_s.strip
  end

  def model_name
    ENV.fetch('GEMINI_MODEL', 'gemini-2.5-flash')
  end

  def fetch_gemini_brief
    uri = URI("#{GEMINI_BASE_URL}/#{model_name}:generateContent")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.open_timeout = OPEN_TIMEOUT
    http.read_timeout = READ_TIMEOUT

    request = Net::HTTP::Post.new(uri)
    request['Content-Type'] = 'application/json'
    request['x-goog-api-key'] = api_key
    request.body = gemini_payload.to_json

    response = http.request(request)
    return nil unless response.is_a?(Net::HTTPSuccess)

    parse_gemini_response(response.body)
  rescue StandardError => e
    Rails.logger.warn("[AiFinancialCoachService] Fallback triggered: #{e.class} - #{e.message}")
    nil
  end

  def gemini_payload
    {
      contents: [{ parts: [{ text: build_prompt }] }],
      generationConfig: { temperature: 0.3, responseMimeType: 'application/json' }
    }
  end

  def build_prompt
    lang_label = @locale == 'fr' ? 'French' : 'English'
    symbol = @user.currency_symbol
    category_lines = @metrics[:category_breakdown].map do |item|
      "- #{item[:category].name}: spent #{symbol}#{format('%.2f', item[:spent])} / " \
        "budget #{symbol}#{format('%.2f', item[:category].monthly_budget)} (#{item[:utilization]}%)"
    end.join("\n")

    <<~PROMPT
      You are Aurelia Ledger's Private Wealth Financial Coach. Respond strictly in #{lang_label}.
      Analyze this monthly snapshot for #{@user.name} (currency: #{@user.currency}):
      - Monthly Income: #{symbol}#{format('%.2f', @metrics[:total_income])}
      - Monthly Expenses: #{symbol}#{format('%.2f', @metrics[:total_spent])}
      - Savings Rate: #{@metrics[:savings_rate]}%
      - Total Monthly Budget: #{symbol}#{format('%.2f', @metrics[:total_budget])}
      - Remaining Budget: #{symbol}#{format('%.2f', @metrics[:remaining_budget])}
      Category Breakdown:
      #{category_lines}

      Return valid JSON only with keys: healthScore (0-100), verdict (2-4 words),
      summary (2 sentences with real numbers), overspentAlerts (array), actionableTips (array of 3).
    PROMPT
  end

  def parse_gemini_response(raw_body)
    text = JSON.parse(raw_body).dig('candidates', 0, 'content', 'parts', 0, 'text')
    return nil if text.blank?

    data = JSON.parse(text.gsub(/\A```json\s*|\s*```\z/, '').strip)
    return nil unless valid_brief_payload?(data)

    score = data['healthScore'].to_i.clamp(0, 100)
    {
      health_score: score,
      verdict: data['verdict'].to_s.presence || @fallback.verdict_for(score),
      summary: data['summary'].to_s,
      overspent_alerts: Array(data['overspentAlerts']).map(&:to_s).first(4),
      actionable_tips: Array(data['actionableTips']).map(&:to_s).first(3),
      source: 'ai',
      generated_at: Time.current
    }
  rescue JSON::ParserError
    nil
  end

  def valid_brief_payload?(data)
    data.is_a?(Hash) && data['summary'].present? && data['actionableTips'].is_a?(Array)
  end
end
