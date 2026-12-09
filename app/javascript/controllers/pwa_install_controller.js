import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "popover"]

  connect() {
    this.deferredPrompt = null
    this.registerServiceWorker()

    if (this.isStandalone()) {
      if (this.hasButtonTarget) this.buttonTarget.classList.add("hidden")
      return
    }

    this.boundBeforeInstall = (e) => {
      e.preventDefault()
      this.deferredPrompt = e
    }
    this.boundInstalled = () => {
      this.deferredPrompt = null
      if (this.hasButtonTarget) this.buttonTarget.classList.add("hidden")
      if (this.hasPopoverTarget) this.popoverTarget.classList.add("hidden")
    }

    window.addEventListener("beforeinstallprompt", this.boundBeforeInstall)
    window.addEventListener("appinstalled", this.boundInstalled)
  }

  disconnect() {
    window.removeEventListener("beforeinstallprompt", this.boundBeforeInstall)
    window.removeEventListener("appinstalled", this.boundInstalled)
  }

  async install() {
    if (this.deferredPrompt) {
      this.deferredPrompt.prompt()
      await this.deferredPrompt.userChoice
      this.deferredPrompt = null
      return
    }
    if (this.hasPopoverTarget) {
      this.popoverTarget.classList.toggle("hidden")
    }
  }

  closePopover() {
    if (this.hasPopoverTarget) {
      this.popoverTarget.classList.add("hidden")
    }
  }

  isStandalone() {
    return window.matchMedia("(display-mode: standalone)").matches || window.navigator.standalone === true
  }

  registerServiceWorker() {
    if ("serviceWorker" in navigator) {
      navigator.serviceWorker.register("/sw.js").catch(() => {})
    }
  }
}
