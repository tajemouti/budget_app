import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["overlay", "message", "wakeupBadge", "dismissButton"]
  static values = {
    defaultMessage: String,
    wakingMessage: String,
    debounceMs: { type: Number, default: 250 },
    wakeupMs: { type: Number, default: 3000 },
    dismissMs: { type: Number, default: 5000 }
  }

  connect() {
    this.showTimer = null
    this.wakeupTimer = null
    this.dismissTimer = null
    this.isVisible = false

    // Guarantee clean hidden state on connect
    this.clearTimers()
    this.hideOverlay()

    this.boundVisit = () => this.scheduleShow(false)
    this.boundSubmitStart = (e) => this.handleSubmitStart(e)
    this.boundEnd = () => this.dismiss()
    this.boundClick = (e) => this.handleImmediateClick(e)
    this.boundKeydown = (e) => this.handleKeydown(e)

    // Trigger ONLY on explicit user navigations and form submissions (never turbo:before-fetch-request)
    document.addEventListener("turbo:visit", this.boundVisit)
    document.addEventListener("turbo:submit-start", this.boundSubmitStart)
    document.addEventListener("click", this.boundClick)

    // Clean teardown on every terminal lifecycle event
    document.addEventListener("turbo:load", this.boundEnd)
    document.addEventListener("turbo:render", this.boundEnd)
    document.addEventListener("turbo:submit-end", this.boundEnd)
    document.addEventListener("turbo:frame-load", this.boundEnd)
    document.addEventListener("turbo:fetch-request-error", this.boundEnd)
    document.addEventListener("turbo:before-cache", this.boundEnd)
    window.addEventListener("pageshow", this.boundEnd)
    document.addEventListener("keydown", this.boundKeydown)
  }

  disconnect() {
    this.clearTimers()
    this.hideOverlay()

    document.removeEventListener("turbo:visit", this.boundVisit)
    document.removeEventListener("turbo:submit-start", this.boundSubmitStart)
    document.removeEventListener("click", this.boundClick)

    document.removeEventListener("turbo:load", this.boundEnd)
    document.removeEventListener("turbo:render", this.boundEnd)
    document.removeEventListener("turbo:submit-end", this.boundEnd)
    document.removeEventListener("turbo:frame-load", this.boundEnd)
    document.removeEventListener("turbo:fetch-request-error", this.boundEnd)
    document.removeEventListener("turbo:before-cache", this.boundEnd)
    window.removeEventListener("pageshow", this.boundEnd)
    document.removeEventListener("keydown", this.boundKeydown)
  }

  handleImmediateClick(event) {
    const trigger = event.target.closest("[data-loader-immediate='true']")
    if (!trigger) return
    this.scheduleShow(true)
  }

  handleSubmitStart(event) {
    const form = event.target
    if (!form) return

    // Skip inline Turbo Frame forms (e.g. AI Financial Coach uses its own shimmer skeleton)
    if (form.closest && form.closest("turbo-frame#ai_coach_panel")) return
    if (form.action && (form.action.includes("/ai_insights") || form.action.endsWith(".csv"))) return

    const frameTarget = form.getAttribute && form.getAttribute("data-turbo-frame")
    if (frameTarget && frameTarget !== "_top") return

    this.scheduleShow(false)
  }

  handleKeydown(event) {
    if (event.key === "Escape" && this.isVisible) {
      this.dismiss()
    }
  }

  dismiss() {
    this.clearTimers()
    this.hideOverlay()
  }

  scheduleShow(immediate) {
    this.clearTimers()

    if (this.hasMessageTarget) {
      this.messageTarget.textContent = this.defaultMessageValue
    }
    if (this.hasWakeupBadgeTarget) {
      this.wakeupBadgeTarget.classList.add("hidden")
    }
    if (this.hasDismissButtonTarget) {
      this.dismissButtonTarget.hidden = true
      this.dismissButtonTarget.classList.add("hidden")
    }

    if (immediate) {
      this.showOverlay()
    } else {
      this.showTimer = setTimeout(() => this.showOverlay(), this.debounceMsValue)
    }

    this.wakeupTimer = setTimeout(() => {
      this.showOverlay()
      if (this.hasMessageTarget) {
        this.messageTarget.textContent = this.wakingMessageValue
      }
      if (this.hasWakeupBadgeTarget) {
        this.wakeupBadgeTarget.classList.remove("hidden")
      }
    }, this.wakeupMsValue)

    this.dismissTimer = setTimeout(() => {
      if (this.isVisible && this.hasDismissButtonTarget) {
        this.dismissButtonTarget.hidden = false
        this.dismissButtonTarget.classList.remove("hidden")
      }
    }, this.dismissMsValue)
  }

  showOverlay() {
    if (!this.hasOverlayTarget) return
    this.isVisible = true
    this.overlayTarget.hidden = false
    this.overlayTarget.classList.remove("hidden", "opacity-0", "pointer-events-none")
    this.overlayTarget.classList.add("flex", "opacity-100")
    this.overlayTarget.setAttribute("aria-hidden", "false")
  }

  hideOverlay() {
    if (!this.hasOverlayTarget) return
    this.isVisible = false
    this.overlayTarget.hidden = true
    this.overlayTarget.classList.add("hidden", "opacity-0", "pointer-events-none")
    this.overlayTarget.classList.remove("flex", "opacity-100")
    this.overlayTarget.setAttribute("aria-hidden", "true")
    if (this.hasDismissButtonTarget) {
      this.dismissButtonTarget.hidden = true
      this.dismissButtonTarget.classList.add("hidden")
    }
  }

  clearTimers() {
    if (this.showTimer) {
      clearTimeout(this.showTimer)
      this.showTimer = null
    }
    if (this.wakeupTimer) {
      clearTimeout(this.wakeupTimer)
      this.wakeupTimer = null
    }
    if (this.dismissTimer) {
      clearTimeout(this.dismissTimer)
      this.dismissTimer = null
    }
  }
}
