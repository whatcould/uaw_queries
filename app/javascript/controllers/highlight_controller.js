import { Controller } from "@hotwired/stimulus"
import hljs from "highlight.js"

export default class extends Controller {
  static targets = ["code"]

  connect() {
    if (this.hasCodeTarget) hljs.highlightElement(this.codeTarget)
  }
}
