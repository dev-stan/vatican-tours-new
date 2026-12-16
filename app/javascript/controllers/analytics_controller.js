import { Controller } from "@hotwired/stimulus"

// Sends a GA4 event: through gtag when it's on the page, and onto the dataLayer for Tag Manager either way.
//   on click: data-controller="analytics" data-action="analytics#track" data-analytics-event-param="whatsapp_click"
//   on load:  data-controller="analytics" data-analytics-event-value="generate_lead"
export default class extends Controller {
  static values = { event: String }

  connect() {
    if (this.eventValue) this.#send(this.eventValue)
  }

  track({ params: { event } }) {
    this.#send(event)
  }

  #send(name) {
    if (typeof window.gtag === "function") {
      window.gtag("event", name)
    } else {
      window.dataLayer = window.dataLayer || []
      window.dataLayer.push({ event: name })
    }
  }
}
