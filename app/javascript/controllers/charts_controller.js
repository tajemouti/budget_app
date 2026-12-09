import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["donutCanvas", "trendCanvas"]
  static values = {
    donut: Object,
    trend: Object,
    currencySymbol: String,
    incomeLabel: String,
    expensesLabel: String
  }

  connect() {
    this.boundThemeChange = () => this.renderCharts()
    window.addEventListener("budget-ledger:theme-changed", this.boundThemeChange)
    this.waitForChartAndRender()
  }

  disconnect() {
    window.removeEventListener("budget-ledger:theme-changed", this.boundThemeChange)
    this.destroyCharts()
  }

  waitForChartAndRender(attempts = 0) {
    if (window.Chart) {
      this.renderCharts()
    } else if (attempts < 25) {
      setTimeout(() => this.waitForChartAndRender(attempts + 1), 120)
    }
  }

  destroyCharts() {
    if (this.donutChart) {
      this.donutChart.destroy()
      this.donutChart = null
    }
    if (this.trendChart) {
      this.trendChart.destroy()
      this.trendChart = null
    }
  }

  renderCharts() {
    if (!window.Chart) return
    this.destroyCharts()

    const isDark = document.documentElement.classList.contains("dark")
    const textColor = isDark ? "#D6D1C7" : "#475569"
    const gridColor = isDark ? "rgba(245, 242, 235, 0.08)" : "rgba(20, 24, 36, 0.08)"
    const symbol = this.currencySymbolValue || "$"

    if (this.hasDonutCanvasTarget && this.donutValue.values && this.donutValue.values.length > 0) {
      this.donutChart = new window.Chart(this.donutCanvasTarget, {
        type: "doughnut",
        data: {
          labels: this.donutValue.labels,
          datasets: [{
            data: this.donutValue.values,
            backgroundColor: this.donutValue.colors,
            borderColor: isDark ? "#1C1A17" : "#FFFFFF",
            borderWidth: 3,
            hoverOffset: 6
          }]
        },
        options: {
          responsive: true,
          maintainAspectRatio: false,
          cutout: "66%",
          plugins: {
            legend: {
              position: "bottom",
              labels: {
                color: textColor,
                usePointStyle: true,
                pointStyle: "circle",
                padding: 14,
                font: { family: "Plus Jakarta Sans", size: 12 }
              }
            },
            tooltip: {
              callbacks: {
                label: (ctx) => ` ${ctx.label}: ${symbol}${Number(ctx.parsed).toLocaleString(undefined, { minimumFractionDigits: 2 })}`
              }
            }
          }
        }
      })
    }

    if (this.hasTrendCanvasTarget && this.trendValue.labels) {
      this.trendChart = new window.Chart(this.trendCanvasTarget, {
        type: "bar",
        data: {
          labels: this.trendValue.labels,
          datasets: [
            {
              label: this.incomeLabelValue || "Income",
              data: this.trendValue.income,
              backgroundColor: isDark ? "rgba(21, 128, 61, 0.85)" : "rgba(21, 128, 61, 0.82)",
              borderRadius: 6,
              maxBarThickness: 24
            },
            {
              label: this.expensesLabelValue || "Expenses",
              data: this.trendValue.expenses,
              backgroundColor: isDark ? "rgba(234, 179, 8, 0.85)" : "rgba(180, 83, 9, 0.85)",
              borderRadius: 6,
              maxBarThickness: 24
            }
          ]
        },
        options: {
          responsive: true,
          maintainAspectRatio: false,
          scales: {
            x: {
              grid: { display: false },
              ticks: { color: textColor, font: { family: "Plus Jakarta Sans", size: 11 } }
            },
            y: {
              beginAtZero: true,
              grid: { color: gridColor },
              ticks: {
                color: textColor,
                font: { family: "JetBrains Mono", size: 11 },
                callback: (val) => `${symbol}${Number(val).toLocaleString()}`
              }
            }
          },
          plugins: {
            legend: {
              position: "top",
              align: "end",
              labels: {
                color: textColor,
                usePointStyle: true,
                pointStyle: "circle",
                font: { family: "Plus Jakarta Sans", size: 12 }
              }
            },
            tooltip: {
              callbacks: {
                label: (ctx) => ` ${ctx.dataset.label}: ${symbol}${Number(ctx.parsed.y).toLocaleString(undefined, { minimumFractionDigits: 2 })}`
              }
            }
          }
        }
      })
    }
  }
}
