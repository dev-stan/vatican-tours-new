import { Controller } from "@hotwired/stimulus"

// Keeps a horizontal scroller where it was when a Turbo frame around it is swapped for a new copy (the region bar
// filtering the posts below it): the old copy's position is saved before the swap and given to the new one. On a
// fresh page, it scrolls the current item (aria-current) into view instead, when it's out of sight.
const positions = new Map()

export default class extends Controller {
  static values = { key: String }

  connect() {
    this.save = this.save.bind(this)
    document.addEventListener("turbo:before-frame-render", this.save)

    if (positions.has(this.keyValue)) {
      this.element.scrollLeft = positions.get(this.keyValue)
      positions.delete(this.keyValue)
    } else {
      this.revealCurrent()
    }
  }

  disconnect() {
    document.removeEventListener("turbo:before-frame-render", this.save)
  }

  save(event) {
    if (event.target.contains(this.element)) positions.set(this.keyValue, this.element.scrollLeft)
  }

  revealCurrent() {
    const current = this.element.querySelector("[aria-current]")
    if (!current) return

    const box = this.element.getBoundingClientRect()
    const item = current.getBoundingClientRect()
    if (item.left >= box.left && item.right <= box.right) return

    // Centre it, as far as the row allows
    this.element.scrollLeft += item.left - box.left - (box.width - item.width) / 2
  }
}
