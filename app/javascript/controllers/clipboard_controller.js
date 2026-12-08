import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["source", "button"]

  async copy() {
    try {
      await navigator.clipboard.writeText(this.sourceTarget.value)
      this.buttonTarget.textContent = "Copied"
      this.buttonTarget.removeAttribute("title")
    } catch {
      this.sourceTarget.focus()
      this.sourceTarget.select()
      this.buttonTarget.textContent = "Copy Manually"
      this.buttonTarget.setAttribute("title", "Automatic copying is unavailable. The link is selected; copy it manually.")
    }
  }
}
