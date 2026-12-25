import { Controller } from "@hotwired/stimulus"
import hljs from "highlight.js"

export default class extends Controller {
  static targets = ["source"]
  static values = {
    databaseid: Number
  }

  connect() {
    if (!this.hasSourceTarget) return

    hljs.highlightElement(this.sourceTarget)
    const sql = this.sourceTarget.innerText
    const regex = /\b(?:FROM|JOIN|UPDATE|INTO|TRUNCATE(?:\s+TABLE)?|DELETE\s+FROM)\s+([`"'\[]?[\w]+[`"'\]]?(?:\.[`"'\[]?[\w]+[`"'\]]?)?)/gi
    const matches = sql.matchAll(regex)

    for (const match of matches) {
      const name = match[1]
      const nameRegex = new RegExp(`(?<!\\S)${name}(?!\\S)`, "g")
      const walker = document.createTreeWalker(this.sourceTarget, NodeFilter.SHOW_TEXT, {
        acceptNode(node) {
          if (node.parentElement?.closest("a")) return NodeFilter.FILTER_REJECT
          return NodeFilter.FILTER_ACCEPT
        }
      })

      while (walker.nextNode()) {
        const node = walker.currentNode
        if(! nameRegex.test(node.nodeValue)) continue
        const index = node.nodeValue.indexOf(name)

        const link = document.createElement("a")
        link.setAttribute("href", `/source_lookup/${this.databaseidValue}/${name}`)
        link.textContent = name

        const fragment = document.createDocumentFragment()
        if (index > 0) fragment.appendChild(document.createTextNode(node.nodeValue.slice(0, index)))
        fragment.appendChild(link)
        const end = index + name.length
        if (end < node.nodeValue.length) fragment.appendChild(document.createTextNode(node.nodeValue.slice(end)))
        node.parentNode.replaceChild(fragment, node)
        break
      }
    }
  }
}
