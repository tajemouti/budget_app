import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["overlay", "message", "wakeupBadge"]
  static values = {
    defaultMessage: String,
    wakingMessage: String,
    debounceMs: { type: Number, default: 250 },
    wakeupMs: { type: Number, default: 3000 }
  }

  connect() {
    this.showTimer = null
    this.wakeupTimer = null
    this.activeRequests = 0

    this.boundStart = (e) => this.handleStart(e)
    this.boundEnd = () => this.handleEnd()
    this.boundClick = (e) => this.handleImmediateClick(e)

    document.addEventListener("turbo:visit", this.boundStart)
    document.addEventListener("turbo:submit-start", this.boundStart)
    document.addEventListener("turbo:before-fetch-request", this.boundStart)

    document.addEventListener("turbo:load", this.boundEnd)
    document.addEventListener("turbo:submit-end", this.boundEnd)
    document.addEventListener("turbo:render", this.boundEnd)
    document.addEventListener("turbo:fetch-request-error", this.boundEnd)
    window.addEventListener("pageshow", this.boundEnd)
    document.addEventListener("click", this.boundClick)
  }

  disconnect() {
    this.clearTimers()
    document.removeEventListener("turbo:visit", this.boundStart)
    document.removeEventListener("turbo:submit-start", this.boundStart)
    document.removeEventListener("turbo:before-fetch-request", this.boundStart)

    document.removeEventListener("turbo:load", this.boundEnd)
    document.removeEventListener("turbo:submit-end", this.boundEnd)
    document.removeEventListener("turbo:render", this.boundEnd)
    document.removeEventListener("turbo:fetch-request-error", this.boundEnd)
    window.removeEventListener("pageshow", this.boundEnd)
    document.removeEventListener("click", this.boundClick)
  }

  handleImmediateClick(event) {
    const trigger = event.target.closest("[data-loader-immediate='true']")
    if (!trigger) return
    this.scheduleShow(true)
  }

  handleStart(event) {
    // Let the AI Coach Turbo Frame use its own in-card gold shimmer skeleton
    if (event.target && event.target.id === "ai_coach_panel") return
    if (event.detail && event.detail.fetchOptions && event.detail.url) {
      const urlStr = event.detail.url.toString()
      if (urlStr.includes("/ai_insights") || urlStr.endsWith(".csv")) return
    }

    const form = event.target && event.target.closest ? event.target.closest("form") : null
    if (form && form.action && form.action.includes("/ai_insights")) return

    this.scheduleShow(false)
  }

  handleEnd() {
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
  }

  showOverlay() {
    if (!this.hasOverlayTarget) return
    this.overlayTarget.classList.remove("hidden", "opacity-0", "pointer-events-none")
    this.overlayTarget.classList.add("flex", "opacity-100")
    this.overlayTarget.setAttribute("aria-hidden", "false")
  }

  hideOverlay() {
    if (!this.hasOverlayTarget) return
    this.overlayTarget.classList.add("hidden", "opacity-0", "pointer-events-none")
    this.overlayTarget.classList.remove("flex", "opacity-100")
    this.overlayTarget.setAttribute("aria-hidden", "true")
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
  }
}
