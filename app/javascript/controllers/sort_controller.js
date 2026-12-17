import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["header"]
  static values = { default: String }

  connect() {
    const sort = new URL(window.location.href).searchParams.get("sort") || this.defaultValue || "average_runtime"
    this.markActive(sort)
  }

  sort(event) {
    event.preventDefault()
    const field = event.currentTarget.dataset.sortFieldValue
    const url = new URL(window.location.href)

    url.searchParams.set("sort", field)
    url.searchParams.delete("page")

    this.markActive(field)

    const frame = this.element.closest("turbo-frame")
    if (frame) {
      frame.src = url.toString()
    } else {
      Turbo.visit(url.toString())
    }
    window.history.replaceState(window.history.state, "", url.toString())
  }

  markActive(sort) {
    this.headerTargets.forEach((header) => {
      const active = header.dataset.sortFieldValue === sort
      header.classList.toggle("is-active", active)

      const indicator = header.querySelector("[data-sort-indicator]")
      if (indicator) indicator.textContent = active ? "↓" : ""
    })
  }
}
