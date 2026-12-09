<p align="center">
  <a href="https://ajrass.vercel.app" target="_blank" rel="noopener noreferrer">
    <img src="public/brand/ajrass-logo-3d.svg" alt="Ajrass Tajemouti 3D Brand Logo" width="120" />
  </a>
</p>

<a name="readme-top"></a>

<div align="center">

# Budget Ledger — Smart Personal Finance & Private Wealth Manager

**A modern, full-stack Ruby on Rails + PostgreSQL personal finance platform styled with Tailwind CSS, Hotwire (Turbo & Stimulus), interactive Chart.js analytics, CSV export, bilingual EN/FR i18n, PWA support, and a server-side AI Financial Coach.**

</div>

---

## Table of Contents

- [About the Project](#about-the-project)
  - [Tech Stack](#tech-stack)
  - [Key Features](#key-features)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Installation](#installation)
  - [Environment Variables](#environment-variables)
  - [Running Tests & Linting](#running-tests--linting)
- [Deployment (Render)](#deployment-render)
- [Author](#author)
- [License](#license)

---

## About the Project

**Budget Ledger** is a production-grade modernization of the original student Budget App into an editorial **Private Wealth Ivory & Vault Gold** fintech application. Designed for clarity, security, and instant evaluation:

- **One-Click Live Demo Account:** Reviewers can sign in with a single click (`POST /demo_session`) into a pre-seeded account (`demo@budgetledger.app`) featuring 6 budget categories and 39 realistic multi-month income and expense records.
- **Strict Per-User Data Isolation:** Every category, transaction, and analytics query is strictly scoped to `current_user` with PostgreSQL indexes and zero N+1 SQL aggregations.

### Tech Stack

- **Backend:** Ruby on Rails 7.2, Ruby 3.4, Devise Authentication
- **Database:** PostgreSQL with indexed aggregations (`GROUP BY`, `DATE_TRUNC`)
- **Frontend:** Tailwind CSS v4 (`tailwindcss-rails`), Hotwire (Turbo Frames & Stimulus), Chart.js
- **AI Coaching:** Server-side `AiFinancialCoachService` using Ruby's built-in `Net::HTTP` + Google Gemini (`gemini-2.5-flash`) with a zero-breakage deterministic **50/30/20 Financial Engine** fallback
- **Quality & Testing:** RSpec, FactoryBot, RuboCop

### Key Features

- **Executive Wealth Dashboard:** Monthly KPI strip (Total Spent, Total Income, Net Savings Rate, Remaining Budget, Most Active Category) formatted in `tabular-nums` across `USD`, `EUR`, `MAD`, and `CAD`.
- **Category Budget Health Cards:** Animated monthly budget progress bars with Emerald (`<75%`), Burnished Amber (`75–99%`), and Wine Crimson (`≥100%`) utilization indicators.
- **Interactive Financial Charts:** Spending by Category Donut Chart and 6-Month Income vs. Expense Cashflow Bar Chart adapting dynamically to Light/Dark themes.
- **Full Ledger CRUD & One-Click CSV Export:** Search by merchant/notes, filter by category, flow type (`Expense` / `Income`), and date range, then export filtered entries via `GET /transactions.csv`.
- **Server-Side AI Financial Coach:** Generates a structured JSON brief (`healthScore`, `verdict`, `summary`, `overspentAlerts`, `actionableTips`) inside a Turbo Frame without full-page reloads.
- **Editorial Theme, Bilingual i18n & PWA:** Light ("Private Wealth Ivory") and Dark ("Vault Charcoal & Champagne Gold") modes, native Rails `EN / FR` switcher, custom SVG vault favicon, Web App Manifest, safe Service Worker, and Footer **Install App** button.

---

## Getting Started

### Prerequisites

- Ruby `>= 3.2` (developed on Ruby `3.4.9`)
- PostgreSQL `>= 14`
- Bundler

### Installation

```bash
git clone https://github.com/tajemouti/budget_app.git
cd budget_app
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/dev
```

Visit `http://localhost:3000` and click **Try Live Demo Account** to explore immediately.

### Environment Variables

Copy `.env.example` and configure your environment:

```bash
cp .env.example .env
```

| Variable | Required | Description |
| :--- | :---: | :--- |
| `DATABASE_URL` | Production | PostgreSQL connection URL |
| `SECRET_KEY_BASE` | Production | Rails secret key base |
| `GEMINI_API_KEY` | Optional | Google Gemini API key for live AI coaching (falls back automatically to deterministic 50/30/20 engine if unset) |
| `GEMINI_MODEL` | Optional | Defaults to `gemini-2.5-flash` |

### Running Tests & Linting

```bash
bundle exec rspec
bundle exec rubocop
bin/rails tailwindcss:build
```

---

## Deployment (Render)

This repository includes a ready-to-deploy [`render.yaml`](render.yaml) Blueprint and [`bin/render-build.sh`](bin/render-build.sh) build script that installs gems, precompiles Tailwind/Sprockets assets, runs PostgreSQL migrations, and idempotently seeds the demo account.

---

## Author

**Ajrass Tajemouti**

- Portfolio: [ajrass.vercel.app](https://ajrass.vercel.app)
- GitHub: [@tajemouti](https://github.com/tajemouti)
- LinkedIn: [linkedin.com/in/ajrass](https://linkedin.com/in/ajrass)

---

## License

This project is [MIT](/LICENSE) licensed.
