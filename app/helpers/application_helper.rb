module ApplicationHelper
  ICON_SVG_PATHS = {
    'home' => '<path d="M3 10.5L12 3l9 7.5"/><path d="M5 9.5V20h14V9.5"/><path d="M9 20v-6h6v6"/>',
    'utensils' => '<path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2"/><path d="M7 2v20"/>' \
                  '<path d="M21 15V2a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3Zm0 0v7"/>',
    'car' => '<path d="M19 17h2c.6 0 1-.4 1-1v-3c0-.9-.7-1.7-1.5-1.9L18 10l-2-4H8L6 10l-2.5 1.1' \
             'C2.7 11.3 2 12.1 2 13v3c0 .6.4 1 1 1h2"/><circle cx="7" cy="17" r="2"/>' \
             '<circle cx="17" cy="17" r="2"/>',
    'heart' => '<path d="M19 14c1.49-1.46 3-3.21 3-5.5A5.5 5.5 0 0 0 16.5 3c-1.76 0-3 .5-4.5 2' \
               '-1.5-1.5-2.74-2-4.5-2A5.5 5.5 0 0 0 2 8.5c0 2.3 1.5 4.05 3 5.5l7 7Z"/>',
    'plane' => '<path d="M17.8 19.2 16 11l3.5-3.5C21 6 21.5 4 21 3c-1-.5-3 0-4.5 1.5L13 8 ' \
               '4.8 6.2c-.5-.1-.9.1-1.1.5l-.3.5c-.2.5-.1 1 .3 1.3L9 12l-2 3H4l-1 1 3 2 2 3 ' \
               '1-1v-3l3-2 3.5 5.3c.3.4.8.5 1.3.3l.5-.2c.4-.3.6-.7.5-1.2z"/>',
    'landmark' => '<line x1="3" x2="21" y1="22" y2="22"/><line x1="6" x2="6" y1="18" y2="11"/>' \
                  '<line x1="10" x2="10" y1="18" y2="11"/><line x1="14" x2="14" y1="18" y2="11"/>' \
                  '<line x1="18" x2="18" y1="18" y2="11"/><polygon points="12 2 20 7 4 7"/>',
    'shopping-bag' => '<path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4Z"/>' \
                      '<path d="M3 6h18"/><path d="M16 10a4 4 0 0 1-8 0"/>',
    'briefcase' => '<rect width="20" height="14" x="2" y="7" rx="2" ry="2"/>' \
                   '<path d="M16 21V5a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v16"/>',
    'bolt' => '<polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/>',
    'graduation-cap' => '<path d="M22 10v6M2 10l10-5 10 5-10 5z"/><path d="M6 12v5c3 3 9 3 12 0v-5"/>',
    'coffee' => '<path d="M17 8h1a4 4 0 1 1 0 8h-1"/><path d="M3 8h14v9a4 4 0 0 1-4 4H7a4 4 0 0 1-4-4Z"/>' \
                '<line x1="6" x2="6" y1="2" y2="4"/><line x1="10" x2="10" y1="2" y2="4"/>' \
                '<line x1="14" x2="14" y1="2" y2="4"/>',
    'film' => '<rect width="18" height="18" x="3" y="3" rx="2"/><path d="M7 3v18M17 3v18"/>' \
              '<path d="M3 7.5h4M17 7.5h4M3 12h18M3 16.5h4M17 16.5h4"/>'
  }.freeze

  DEFAULT_ICON_SVG = '<circle cx="12" cy="12" r="9"/><path d="M12 8v8M8 12h8"/>'.freeze

  def format_money(amount, currency: current_currency)
    symbol = User::CURRENCY_SYMBOLS.fetch(currency.to_s, '$')
    value = amount.to_f
    sign = value.negative? ? '-' : ''
    formatted = number_with_precision(value.abs, precision: 2, delimiter: ',')
    "#{sign}#{symbol}#{formatted}"
  end

  def budget_bar_color_class(status)
    case status.to_sym
    when :exceeded
      'bg-[#BE123C]'
    when :warning
      'bg-[#D97706]'
    else
      'bg-[#15803D]'
    end
  end

  def budget_badge_class(status)
    case status.to_sym
    when :exceeded
      'bg-[#BE123C]/10 text-[#BE123C] dark:bg-[#BE123C]/20 dark:text-[#FDA4AF] border-[#BE123C]/25'
    when :warning
      'bg-[#D97706]/10 text-[#B45309] dark:bg-[#D97706]/20 dark:text-[#FCD34D] border-[#D97706]/25'
    else
      'bg-[#15803D]/10 text-[#15803D] dark:bg-[#15803D]/20 dark:text-[#86EFAC] border-[#15803D]/25'
    end
  end

  def category_icon_svg(icon_name, classes: 'w-5 h-5')
    path = ICON_SVG_PATHS.fetch(icon_name.to_s, DEFAULT_ICON_SVG)
    content_tag(:svg, path.html_safe,
                class: classes,
                viewBox: '0 0 24 24',
                fill: 'none',
                stroke: 'currentColor',
                'stroke-width': '1.75',
                'stroke-linecap': 'round',
                'stroke-linejoin': 'round',
                'aria-hidden': 'true')
  end
end
