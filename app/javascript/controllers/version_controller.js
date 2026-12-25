import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container"]

  async show(event) {
    event.preventDefault()
    const button = event.currentTarget
    const url = event.params.url
    if (!url || button.disabled) return

    button.disabled = true
    const response = await fetch(url, {
      headers: { "Accept": "text/html", "X-Requested-With": "XMLHttpRequest" }
    })
    if (!response.ok) {
      button.disabled = false
      return
    }

    this.containerTarget.insertAdjacentHTML("beforeend", await response.text())
    button.remove()
  }
}
