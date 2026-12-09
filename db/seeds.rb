# Idempotent seed for Aurelia Ledger demo account & realistic multi-month financial data
demo_user = User.find_or_initialize_by(email: User::DEMO_EMAIL)
demo_user.assign_attributes(
  name: 'Claire Moreau',
  currency: 'USD',
  locale: 'en'
)
if demo_user.new_record?
  demo_user.password = 'AureliaDemo2026!'
  demo_user.password_confirmation = 'AureliaDemo2026!'
end
demo_user.save!

categories_data = [
  { name: 'Housing & Utilities', icon: 'home', color_accent: '#1D4ED8', monthly_budget: 1850.00 },
  { name: 'Dining & Groceries', icon: 'utensils', color_accent: '#B45309', monthly_budget: 720.00 },
  { name: 'Mobility & Transit', icon: 'car', color_accent: '#0F766E', monthly_budget: 340.00 },
  { name: 'Health & Wellness', icon: 'heart', color_accent: '#15803D', monthly_budget: 280.00 },
  { name: 'Travel & Leisure', icon: 'plane', color_accent: '#7C3AED', monthly_budget: 450.00 },
  { name: 'Wealth & Income', icon: 'landmark', color_accent: '#A16207', monthly_budget: 500.00 }
]

categories = {}
categories_data.each do |attrs|
  cat = demo_user.categories.find_or_initialize_by(name: attrs[:name])
  cat.assign_attributes(attrs.except(:name))
  cat.save!
  categories[attrs[:name]] = cat
end

now = Time.current
current_month_start = now.beginning_of_month

transactions_data = [
  # Current month — Income
  { name: 'Monthly Executive Salary', amount: 6450.00, type: :income, category: 'Wealth & Income',
    occurred_at: current_month_start + 1.day + 9.hours, notes: 'Direct deposit — Senior Product Engineering' },
  { name: 'Advisory Retainer Payout', amount: 850.00, type: :income, category: 'Wealth & Income',
    occurred_at: current_month_start + 4.days + 14.hours, notes: 'Quarterly architecture review retainer' },

  # Current month — Housing & Utilities (~91% amber warning)
  { name: 'Residences Parkview Lease', amount: 1550.00, type: :expense, category: 'Housing & Utilities',
    occurred_at: current_month_start + 1.day + 10.hours, notes: 'Monthly apartment rent' },
  { name: 'ConEdison Clean Energy', amount: 88.40, type: :expense, category: 'Housing & Utilities',
    occurred_at: current_month_start + 3.days + 11.hours, notes: 'Electric & gas billing' },
  { name: 'Fiber Optic Gigabit Internet', amount: 65.00, type: :expense, category: 'Housing & Utilities',
    occurred_at: current_month_start + 5.days + 8.hours, notes: 'Home studio connectivity' },

  # Current month — Dining & Groceries (~107% overspent crimson alert!)
  { name: 'Whole Foods Market', amount: 214.60, type: :expense, category: 'Dining & Groceries',
    occurred_at: current_month_start + 2.days + 18.hours, notes: 'Weekly organic groceries' },
  { name: 'Bistro L’Atelier Dinner', amount: 168.50, type: :expense, category: 'Dining & Groceries',
    occurred_at: current_month_start + 4.days + 20.hours, notes: 'Client anniversary dinner' },
  { name: 'Artisan Roasters & Bakery', amount: 54.25, type: :expense, category: 'Dining & Groceries',
    occurred_at: current_month_start + 6.days + 9.hours, notes: 'Single-origin espresso beans & pastries' },
  { name: 'Trader Joe’s Provisions', amount: 189.90, type: :expense, category: 'Dining & Groceries',
    occurred_at: current_month_start + 7.days + 17.hours, notes: 'Pantry restock & fresh produce' },
  { name: 'Maison Verbena Tasting Menu', amount: 145.00, type: :expense, category: 'Dining & Groceries',
    occurred_at: [current_month_start + 8.days + 19.hours, now - 2.hours].min, notes: 'Weekend celebration dinner' },

  # Current month — Mobility & Transit (~62% healthy emerald)
  { name: 'Metro Express Monthly Pass', amount: 132.00, type: :expense, category: 'Mobility & Transit',
    occurred_at: current_month_start + 1.day + 8.hours, notes: 'Unlimited commuter transit' },
  { name: 'EV Supercharger Station', amount: 46.80, type: :expense, category: 'Mobility & Transit',
    occurred_at: current_month_start + 5.days + 16.hours, notes: 'Weekend coastal drive charge' },
  { name: 'City Airport Shuttle', amount: 34.50, type: :expense, category: 'Mobility & Transit',
    occurred_at: current_month_start + 7.days + 12.hours, notes: 'Terminal transfer' },

  # Current month — Health & Wellness (~68% healthy emerald)
  { name: 'Equinox Athletics Club', amount: 145.00, type: :expense, category: 'Health & Wellness',
    occurred_at: current_month_start + 2.days + 7.hours, notes: 'Monthly fitness membership' },
  { name: 'Apothecary Pharmacy & Vitamins', amount: 48.90, type: :expense, category: 'Health & Wellness',
    occurred_at: current_month_start + 6.days + 15.hours, notes: 'Wellness supplements' },

  # Current month — Travel & Leisure (~82% amber warning)
  { name: 'Boutique Hotel Deposit — Lisbon', amount: 295.00, type: :expense, category: 'Travel & Leisure',
    occurred_at: current_month_start + 3.days + 13.hours, notes: 'Autumn getaway reservation' },
  { name: 'Symphony Hall Concert Tickets', amount: 78.00, type: :expense, category: 'Travel & Leisure',
    occurred_at: current_month_start + 6.days + 19.hours, notes: 'Evening chamber orchestra' },

  # Current month — Wealth & Income (Investment contribution)
  { name: 'Vanguard S&P 500 Auto-Invest', amount: 350.00, type: :expense, category: 'Wealth & Income',
    occurred_at: current_month_start + 2.days + 11.hours, notes: 'Recurring index ETF allocation' },

  # 1 Month Ago
  { name: 'Monthly Executive Salary', amount: 6450.00, type: :income, category: 'Wealth & Income',
    occurred_at: (now - 1.month).beginning_of_month + 1.day, notes: 'Direct deposit' },
  { name: 'Residences Parkview Lease', amount: 1550.00, type: :expense, category: 'Housing & Utilities',
    occurred_at: (now - 1.month).beginning_of_month + 2.days, notes: 'Monthly apartment rent' },
  { name: 'Whole Foods & Fine Groceries', amount: 580.40, type: :expense, category: 'Dining & Groceries',
    occurred_at: (now - 1.month).beginning_of_month + 10.days, notes: 'Monthly household provisions' },
  { name: 'Mobility & Commuter Transit', amount: 245.00, type: :expense, category: 'Mobility & Transit',
    occurred_at: (now - 1.month).beginning_of_month + 14.days, notes: 'Transit pass & EV charging' },
  { name: 'Wellness & Fitness Membership', amount: 210.00, type: :expense, category: 'Health & Wellness',
    occurred_at: (now - 1.month).beginning_of_month + 18.days, notes: 'Club & physio session' },
  { name: 'Coastal Weekend Rail Pass', amount: 310.00, type: :expense, category: 'Travel & Leisure',
    occurred_at: (now - 1.month).beginning_of_month + 22.days, notes: 'Scenic weekend trip' },

  # 2 Months Ago
  { name: 'Monthly Executive Salary', amount: 6200.00, type: :income, category: 'Wealth & Income',
    occurred_at: (now - 2.months).beginning_of_month + 1.day, notes: 'Direct deposit' },
  { name: 'Residences Parkview Lease', amount: 1550.00, type: :expense, category: 'Housing & Utilities',
    occurred_at: (now - 2.months).beginning_of_month + 2.days, notes: 'Monthly apartment rent' },
  { name: 'Culinary & Groceries', amount: 640.00, type: :expense, category: 'Dining & Groceries',
    occurred_at: (now - 2.months).beginning_of_month + 11.days, notes: 'Groceries & bistros' },
  { name: 'Transit & Mobility', amount: 290.00, type: :expense, category: 'Mobility & Transit',
    occurred_at: (now - 2.months).beginning_of_month + 16.days, notes: 'Vehicle maintenance & transit' },
  { name: 'Health & Athletics', amount: 195.00, type: :expense, category: 'Health & Wellness',
    occurred_at: (now - 2.months).beginning_of_month + 20.days, notes: 'Monthly wellness' },

  # 3 Months Ago
  { name: 'Monthly Executive Salary', amount: 6200.00, type: :income, category: 'Wealth & Income',
    occurred_at: (now - 3.months).beginning_of_month + 1.day, notes: 'Direct deposit' },
  { name: 'Residences Parkview Lease', amount: 1550.00, type: :expense, category: 'Housing & Utilities',
    occurred_at: (now - 3.months).beginning_of_month + 2.days, notes: 'Monthly apartment rent' },
  { name: 'Dining & Market Provisions', amount: 615.00, type: :expense, category: 'Dining & Groceries',
    occurred_at: (now - 3.months).beginning_of_month + 12.days, notes: 'Monthly dining' },
  { name: 'Summer Flight Booking', amount: 420.00, type: :expense, category: 'Travel & Leisure',
    occurred_at: (now - 3.months).beginning_of_month + 18.days, notes: 'Round-trip airfare' },

  # 4 Months Ago
  { name: 'Monthly Executive Salary', amount: 6200.00, type: :income, category: 'Wealth & Income',
    occurred_at: (now - 4.months).beginning_of_month + 1.day, notes: 'Direct deposit' },
  { name: 'Housing & Utilities Bundle', amount: 1690.00, type: :expense, category: 'Housing & Utilities',
    occurred_at: (now - 4.months).beginning_of_month + 3.days, notes: 'Rent & utilities' },
  { name: 'Groceries & Restaurants', amount: 590.00, type: :expense, category: 'Dining & Groceries',
    occurred_at: (now - 4.months).beginning_of_month + 15.days, notes: 'Monthly food budget' },

  # 5 Months Ago
  { name: 'Monthly Executive Salary', amount: 6000.00, type: :income, category: 'Wealth & Income',
    occurred_at: (now - 5.months).beginning_of_month + 1.day, notes: 'Direct deposit' },
  { name: 'Housing & Utilities Bundle', amount: 1680.00, type: :expense, category: 'Housing & Utilities',
    occurred_at: (now - 5.months).beginning_of_month + 3.days, notes: 'Rent & utilities' },
  { name: 'Groceries & Dining', amount: 540.00, type: :expense, category: 'Dining & Groceries',
    occurred_at: (now - 5.months).beginning_of_month + 14.days, notes: 'Monthly food budget' }
]

transactions_data.each do |tx|
  payment = demo_user.payments.find_or_initialize_by(
    name: tx[:name],
    occurred_at: tx[:occurred_at].change(usec: 0)
  )
  payment.assign_attributes(
    amount: tx[:amount],
    transaction_type: tx[:type],
    notes: tx[:notes]
  )
  payment.save!

  category = categories[tx[:category]]
  CategoryPayment.find_or_create_by!(category: category, payment: payment) if category
end

puts "Seeded Aurelia Ledger demo account (#{demo_user.email}) with #{demo_user.categories.count} categories and #{demo_user.payments.count} transactions."
