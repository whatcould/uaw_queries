import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "frame"]

  connect() {
    const search = new URL(window.location.href).searchParams.get("search")
    if (search) this.inputTarget.value = search
  }

  disconnect() {
    clearTimeout(this.timeout)
  }

  search() {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => this.navigate(), 300)
  }

  navigate() {
    const url = new URL(this.frameTarget.src || window.location.href, window.location.origin)
    const search = this.inputTarget.value.trim()

    if (search) {
      url.searchParams.set("search", search)
    } else {
      url.searchParams.delete("search")
    }
    url.searchParams.delete("page")

    this.frameTarget.src = url.toString()
    window.history.replaceState(window.history.state, "", url.toString())
  }
}
