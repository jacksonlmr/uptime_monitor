import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "frame"]
  static values = { url: String, expanded: Boolean }

  toggle() {
    if (this.expandedValue) {
      this.frameTarget.innerHTML = ""
      this.buttonTarget.textContent = "Expand"
      this.expandedValue = false
    } else {
      this.frameTarget.setAttribute("src", this.urlValue)
      this.buttonTarget.textContent = "Minimize"
      this.expandedValue = true
    }
  }
}
