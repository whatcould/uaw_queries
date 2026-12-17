import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "frame"]

  connect() {
    const params = new URL(window.location.href).searchParams
    this.inputTargets.forEach((input) => {
      const param = input.dataset.searchParam
      if (!param) return
      const value = params.get(param)
      if (value) input.value = value
    })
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
    const source = this.inputTargets.find((input) => input === document.activeElement) || this.inputTargets[0]
    const activeParam = source?.dataset.searchParam

    this.inputTargets.forEach((input) => {
      const param = input.dataset.searchParam
      if (!param) return

      if (activeParam && param !== activeParam) {
        input.value = ""
        url.searchParams.delete(param)
        return
      }

      const value = input.value.trim()
      if (value) {
        url.searchParams.set(param, value)
      } else {
        url.searchParams.delete(param)
      }
    })

    url.searchParams.delete("page")
    this.frameTarget.src = url.toString()
    window.history.replaceState(window.history.state, "", url.toString())
  }
}
