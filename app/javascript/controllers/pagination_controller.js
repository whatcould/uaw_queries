import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  navigate(event) {
    const link = event.target.closest("a[href]")
    if (!link) return
    if (event.metaKey || event.ctrlKey || event.shiftKey) return

    event.preventDefault()
    this.element.src = link.href
  }
}
