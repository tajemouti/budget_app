import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["sunIcon", "moonIcon"]

  connect() {
    this.syncIcons()
  }

  toggle() {
    const isDark = document.documentElement.classList.toggle("dark")
    localStorage.setItem("budget-ledger-theme", isDark ? "dark" : "light")
    this.syncIcons()
    window.dispatchEvent(new CustomEvent("budget-ledger:theme-changed", { detail: { dark: isDark } }))
  }

  syncIcons() {
    const isDark = document.documentElement.classList.contains("dark")
    if (this.hasSunIconTarget) this.sunIconTarget.classList.toggle("hidden", !isDark)
    if (this.hasMoonIconTarget) this.moonIconTarget.classList.toggle("hidden", isDark)
  }
}
