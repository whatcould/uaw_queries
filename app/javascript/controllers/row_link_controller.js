import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String }

  visit(event) {
    if (event.target.closest("a, button, input, select, textarea, label")) return
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.button > 0) return

    Turbo.visit(this.urlValue)
  }
}
