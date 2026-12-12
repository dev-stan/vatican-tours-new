import { Controller } from "@hotwired/stimulus"

// Fades a horizontal scroller's edges where there's more to scroll: data-fade-left / data-fade-right on the
// element switch on the .scroll-fade mask in application.css.
export default class extends Controller {
  connect() {
    this.update = this.update.bind(this)
    this.element.addEventListener("scroll", this.update, { passive: true })
    this.observer = new ResizeObserver(this.update)
    this.observer.observe(this.element)
    this.update()
  }

  disconnect() {
    this.element.removeEventListener("scroll", this.update)
    this.observer.disconnect()
  }

  update() {
    const { scrollLeft, scrollWidth, clientWidth } = this.element
    this.element.toggleAttribute("data-fade-left", scrollLeft > 1)
    this.element.toggleAttribute("data-fade-right", scrollLeft + clientWidth < scrollWidth - 1)
  }
}
