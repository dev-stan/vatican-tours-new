import { Controller } from "@hotwired/stimulus"

const DAY_LABEL = { weekday: "long", month: "long", day: "numeric", year: "numeric" }
// Group departures with this many seats or fewer say how many are left.
const FEW_LEFT = 4
// The private tour's start times on offer: every quarter hour from 7 AM to 7 PM, Rome time.
const PRIVATE_TIMES = Array.from({ length: 49 }, (_, i) => {
  const minutes = 7 * 60 + i * 15
  return `${String(Math.floor(minutes / 60)).padStart(2, "0")}:${String(minutes % 60).padStart(2, "0")}`
})
const CLOCK_ICON = `<svg width="16" height="16" viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.2" aria-hidden="true"><circle cx="8" cy="8" r="7"/><path d="M8 4v4.3l2.6 1.6"/></svg>`

// Tour page booking card: group/private toggle (for tours selling both), guest steppers, a calendar (opened from the
// "Preferred date" field, closed again once a day is picked) and a running total. Group tours offer the start times
// of their bookable departures; private tours have none set: every day in range is open and the guest
// chooses their own starting time. Book Now expands the contact form, which Turbo
// submits to BookingsController. On wide screens the card sticks like Airbnb's: a card taller than
// the window scrolls until its bottom is in view, then holds there.
export default class extends Controller {
  static targets = [
    "card", "mode", "fromPrice", "count", "step", "note",
    "dateToggle", "calendar", "month", "prev", "next", "days", "dateLabel", "slotsField", "slots",
    "timeField", "time", "timeToggle", "timeLabel", "timeList", "timeNote", "total", "totalLabel",
    "bookButton", "details", "form", "fields", "name", "submitTotal",
    "bar", "barTotal", "barDate"
  ]
  static values = { options: Object, today: String }

  connect() {
    this.options = this.optionsValue
    this.mode = this.options.group ? "group" : "private"
    this.adult = this.tickets.find(ticket => ticket.adult)
    this.guests = this.startingParty()
    this.today = parseDate(this.todayValue)
    this.month = firstOfMonth(this.today)
    this.date = null
    this.departure = null
    // The private tour's starting time, "HH:MM"; the field keeps it when Turbo restores the page from cache.
    this.time = this.hasTimeTarget ? this.timeTarget.value : ""
    this.calendarOpen = false
    this.timesOpen = false

    // A page restored from Turbo's cache may still have the form open, or busy from the last submit.
    this.collapseDetails()
    this.render()

    this.stick = this.stick.bind(this)
    this.resizeObserver = new ResizeObserver(this.stick)
    this.resizeObserver.observe(this.cardTarget)
    window.addEventListener("resize", this.stick)

    if (this.hasBarTarget) {
      this.barObserver = new IntersectionObserver(([entry]) => this.barTarget.classList.toggle("translate-y-full", entry.isIntersecting))
      this.barObserver.observe(this.cardTarget)
    }
  }

  // Two adults, or the party picked on the home page (options.party): its children go on the first child ticket
  // (all on the adult one when the tour has none), within the tour's group size.
  startingParty() {
    const guests = Object.fromEntries(this.tickets.map(ticket => [ticket.id, 0]))
    const party = this.options.party
    const child = this.tickets.find(ticket => !ticket.adult)
    const children = party && child ? party.children : 0
    const adults = party ? party.guests - children : 2

    guests[this.adult.id] = Math.max(1, Math.min(adults, this.maxGuests))
    if (child) guests[child.id] = Math.max(0, Math.min(children, this.maxGuests - guests[this.adult.id]))
    return guests
  }

  disconnect() {
    this.resizeObserver?.disconnect()
    this.barObserver?.disconnect()
    window.removeEventListener("resize", this.stick)
  }

  stick() {
    const gap = 24
    const wide = window.matchMedia("(min-width: 1024px)").matches
    this.cardTarget.style.top = wide ? `${Math.min(gap, window.innerHeight - this.cardTarget.offsetHeight - gap)}px` : ""
  }

  selectMode(event) {
    this.mode = event.currentTarget.dataset.mode
    // Private parties have a lower cap; drop infants, then children, then adults.
    const dropOrder = [...this.tickets].reverse()
    while (this.partySize > this.maxGuests) {
      const ticket = dropOrder.find(ticket => this.guests[ticket.id] > this.minimum(ticket.id))
      if (!ticket) break
      this.guests[ticket.id]--
    }
    this.render()
  }

  increment(event) {
    if (this.partySize < this.maxGuests) this.guests[event.params.guest]++
    this.render()
  }

  decrement(event) {
    const id = event.params.guest
    this.guests[id] = Math.max(this.minimum(id), this.guests[id] - 1)
    this.render()
  }

  previousMonth() {
    this.month = new Date(this.month.getFullYear(), this.month.getMonth() - 1, 1)
    this.renderCalendar()
  }

  nextMonth() {
    this.month = new Date(this.month.getFullYear(), this.month.getMonth() + 1, 1)
    this.renderCalendar()
  }

  toggleCalendar() {
    this.calendarOpen = !this.calendarOpen
    this.renderCalendarState()
    if (this.calendarOpen) this.calendarTarget.querySelector("[aria-pressed=true]")?.focus()
  }

  selectDate(event) {
    this.date = parseDate(event.currentTarget.dataset.date)
    this.calendarOpen = false
    this.render()
    this.dateToggleTarget.focus()
  }

  selectSlot(event) {
    const id = Number(event.currentTarget.dataset.departureId)
    this.departure = this.departuresOn(this.date).find(departure => departure.id === id)
    this.render()
  }

  toggleTimes() {
    this.timesOpen = !this.timesOpen
    this.renderTime()
    if (!this.timesOpen) return
    const option = this.timeListTarget.querySelector("[aria-selected=true]:not(:disabled)") ?? this.timeListTarget.querySelector("button:not(:disabled)")
    option?.scrollIntoView({ block: "center" })
    option?.focus({ preventScroll: true })
  }

  // Clicks inside the time field open, pick or toggle; any other click, or Escape, closes the dropdown.
  closeTimes(event) {
    if (!this.timesOpen) return
    if (event.type === "click" && event.target.isConnected && this.timeFieldTarget.contains(event.target)) return
    const hadFocus = this.timeListTarget.contains(document.activeElement)
    this.timesOpen = false
    this.renderTime()
    if (hadFocus) this.timeToggleTarget.focus()
  }

  // Arrow keys move through the grid of times, three to a row.
  navigateTimes(event) {
    const step = { ArrowLeft: -1, ArrowRight: 1, ArrowUp: -3, ArrowDown: 3 }[event.key]
    if (!step) return
    event.preventDefault()
    const options = [...this.timeListTarget.querySelectorAll("button")]
    let index = options.indexOf(document.activeElement)
    do index += step
    while (options[index]?.disabled)
    options[index]?.focus()
  }

  selectTime(event) {
    this.time = event.currentTarget.dataset.time
    this.timesOpen = false
    this.render()
    this.timeToggleTarget.focus()
  }

  book() {
    if (!this.canBook) return
    this.detailsTarget.inert = false
    this.detailsTarget.dataset.expanded = ""
    this.bookButtonTarget.hidden = true
    this.nameTarget.focus()
  }

  collapseDetails() {
    this.detailsTarget.inert = true
    delete this.detailsTarget.dataset.expanded
    this.bookButtonTarget.hidden = false
    this.formTarget.removeAttribute("aria-busy")
  }

  reveal() {
    this.cardTarget.scrollIntoView({ behavior: "smooth", block: "start" })
  }

  // Rendering

  render() {
    this.ensureSelection()

    const group = this.mode === "group"
    const max = this.maxGuests
    const size = this.partySize

    this.modeTargets.forEach(button => button.setAttribute("aria-pressed", button.dataset.mode === this.mode))
    this.fromPriceTarget.innerHTML = group ? priceHeadline("From", this.adult.price_cents, "per guest") : this.privatePriceLabel

    this.noteTargets.forEach(note => {
      const ticket = this.ticket(note.dataset.guest)
      const detail = group ? (ticket.price_cents ? money(ticket.price_cents) : "free")
        : ticket === this.adult ? (Number.isFinite(max) && `up to ${max} guests`) : "included"
      note.textContent = [ticket.ages, detail].filter(Boolean).join(" · ")
    })

    this.countTargets.forEach(count => count.textContent = this.guests[count.dataset.guest])
    this.stepTargets.forEach(button => {
      const id = button.dataset.bookingGuestParam
      button.disabled = button.dataset.step === "up" ? size >= max : this.guests[id] <= this.minimum(id)
    })

    this.renderCalendar()
    this.renderCalendarState()
    this.slotsFieldTarget.hidden = !group
    this.timeFieldTarget.hidden = group
    if (group) this.renderSlots()
    else this.renderTime()
    this.renderSummary()
    this.renderFields()
  }

  renderCalendar() {
    const year = this.month.getFullYear()
    const month = this.month.getMonth()
    const thisMonth = firstOfMonth(this.today)
    const lastMonth = this.lastDay ? firstOfMonth(parseDate(this.lastDay)) : thisMonth
    // Every private day is open, so only group departures mark theirs with a dot.
    const dot = this.mode === "group" ? `<span class="mt-[3px] size-1 rounded-full bg-navy group-aria-pressed:invisible"></span>` : ""

    this.monthTarget.textContent = this.month.toLocaleDateString("en-US", { month: "long", year: "numeric" })
    this.prevTarget.disabled = this.month <= thisMonth
    this.nextTarget.disabled = this.month >= lastMonth

    const start = new Date(year, month, 1 - new Date(year, month, 1).getDay())
    const end = new Date(year, month + 1, 0)
    end.setDate(end.getDate() + 6 - end.getDay())

    let html = ""
    for (let day = start; day <= end; day = new Date(day.getFullYear(), day.getMonth(), day.getDate() + 1)) {
      const inMonth = day.getMonth() === month
      const open = inMonth && this.openDays.has(formatDate(day))
      const selected = open && this.date && sameDay(day, this.date)

      if (!open) {
        html += `<span class="flex h-12 items-start justify-center pt-1 text-[15px] text-faint" aria-hidden="${!inMonth}">
          <span class="flex size-8 items-center justify-center">${day.getDate()}</span></span>`
        continue
      }

      html += `<button type="button" class="group flex h-12 cursor-pointer flex-col items-center pt-1 text-[15px]"
        data-action="booking#selectDate" data-date="${formatDate(day)}" aria-pressed="${selected}"
        aria-label="${day.toLocaleDateString("en-US", DAY_LABEL)}">
        <span class="flex size-8 items-center justify-center rounded-full transition-colors group-hover:bg-stepper group-aria-pressed:bg-navy group-aria-pressed:text-white">${day.getDate()}</span>
        ${dot}
      </button>`
    }
    this.daysTarget.innerHTML = html
  }

  renderCalendarState() {
    const open = this.calendarOpen && Boolean(this.date)
    this.calendarTarget.hidden = !open
    this.dateToggleTarget.setAttribute("aria-expanded", open)
    this.dateToggleTarget.disabled = !this.date
  }

  renderSlots() {
    const departures = this.departuresOn(this.date)
    if (!departures.length) {
      const hint = this.options.group && this.options.private ? "Try fewer guests or the other tour type." : "Try fewer guests."
      this.slotsTarget.innerHTML = `<p class="text-[15px] text-muted">No start times left for a party of ${this.partySize}. ${hint}</p>`
      return
    }

    const group = this.mode === "group"
    this.slotsTarget.innerHTML = departures.map(departure => {
      const fits = this.fits(departure)
      const note = departure.seats_left === 0 ? (group ? "Sold out" : "Booked")
        : group && (!fits || departure.seats_left <= FEW_LEFT) ? `Only ${departure.seats_left} left` : ""

      return `<button type="button" class="flex h-[52px] w-full cursor-pointer items-center gap-3 rounded-[12px] border border-line bg-white px-4 text-base transition-colors hover:border-ink/40 aria-pressed:border-navy aria-pressed:bg-navy-soft disabled:cursor-default disabled:text-muted disabled:hover:border-line"
        aria-pressed="${departure.id === this.departure?.id}" data-departure-id="${departure.id}"
        data-action="booking#selectSlot" ${fits ? "" : "disabled"}>
        ${CLOCK_ICON} ${departure.time}
        ${note ? `<span class="ml-auto text-[13px] text-navy">${note}</span>` : ""}
      </button>`
    }).join("")
  }

  renderTime() {
    if (this.timeTarget.value !== this.time) this.timeTarget.value = this.time
    this.timeLabelTarget.textContent = this.time ? clockTime(this.time) : "Select a time"
    this.timeLabelTarget.classList.toggle("text-muted", !this.time)
    this.timeToggleTarget.setAttribute("aria-invalid", this.timeTooSoon)
    this.timeToggleTarget.setAttribute("aria-expanded", this.timesOpen)
    this.timeListTarget.hidden = !this.timesOpen

    const day = this.date && formatDate(this.date)
    this.timeListTarget.innerHTML = PRIVATE_TIMES.map(time => {
      const tooSoon = Boolean(day) && `${day}T${time}` <= this.options.private.earliest
      return `<button type="button" role="option" aria-selected="${time === this.time}" data-time="${time}"
        class="h-10 cursor-pointer rounded-[8px] text-[14px] transition-colors hover:bg-stepper aria-selected:bg-navy aria-selected:text-white disabled:cursor-default disabled:text-faint disabled:hover:bg-transparent"
        data-action="booking#selectTime" ${tooSoon ? "disabled" : ""}>${clockTime(time)}</button>`
    }).join("")
    this.timeNoteTarget.textContent = this.timeTooSoon
      ? "Bookings close 24 hours before the start time. Please choose a later time or day."
      : "Any time that suits you, in Rome time. We'll confirm it with you."
    this.timeNoteTarget.classList.toggle("text-navy", this.timeTooSoon)
  }

  renderSummary() {
    const group = this.mode === "group"
    const size = this.partySize
    const amount = this.amount

    this.dateLabelTarget.textContent = this.date
      ? this.date.toLocaleDateString("en-US", { weekday: "short", month: "short", day: "numeric", year: "numeric" })
      : "No dates available"
    this.totalLabelTarget.textContent = group ? `Total · ${plural(size, "ticket")}` : `Total · private, ${plural(size, "guest")}`
    this.totalTarget.textContent = money(amount)
    this.submitTotalTarget.textContent = money(amount)
    this.bookButtonTarget.disabled = !this.canBook

    if (this.hasBarTotalTarget) {
      const time = group ? this.departure?.time : this.time && clockTime(this.time)
      this.barTotalTarget.textContent = money(amount)
      this.barDateTarget.textContent = this.date
        ? [this.date.toLocaleDateString("en-US", { weekday: "short", month: "short", day: "numeric" }), time].filter(Boolean).join(" · ")
        : "No dates available"
    }
  }

  // Hidden inputs carrying the selection, in the shape Bookings::Create takes.
  renderFields() {
    let fields
    if (this.mode === "group") {
      fields = { "booking[departure_id]": this.departure?.id ?? "" }
      this.tickets.forEach(ticket => { if (this.guests[ticket.id] > 0) fields[`booking[tickets][${ticket.id}]`] = this.guests[ticket.id] })
    } else {
      fields = { "booking[tour_id]": this.options.tour_id, "booking[date]": this.date ? formatDate(this.date) : "", "booking[time]": this.time }
      fields[`booking[tickets][${this.privateTier.ticket_id}]`] = 1
      fields["booking[guests]"] = this.partySize
    }

    this.fieldsTarget.replaceChildren(...Object.entries(fields).map(([name, value]) =>
      Object.assign(document.createElement("input"), { type: "hidden", name, value })))
  }

  // Keeps the chosen date and departure valid for the current mode and party size: moves to the next
  // open day if the date no longer has room, and prefers the same start time on the new date.
  ensureSelection() {
    const days = this.mode === "group"
      ? Object.keys(this.departures).filter(day => this.departures[day].some(departure => this.fits(departure))).sort()
      : this.privateDays
    this.openDays = new Set(days)
    this.lastDay = days.at(-1)

    const key = this.date && formatDate(this.date)
    if (!this.openDays.has(key)) {
      const day = days.find(day => day >= (key ?? formatDate(this.today))) ?? days[0]
      this.date = day ? parseDate(day) : null
      if (this.date) this.month = firstOfMonth(this.date)
    }

    if (this.mode === "private") {
      this.departure = null
      return
    }

    const fitting = this.departuresOn(this.date).filter(departure => this.fits(departure))
    if (!fitting.some(departure => departure.id === this.departure?.id)) {
      this.departure = fitting.find(departure => departure.time === this.departure?.time) ?? fitting[0] ?? null
    }
  }

  // Helpers

  // The steppers: group ticket types, or a single "Guest" on a private-only tour.
  get tickets() {
    return this.options.guests
  }

  ticket(id) {
    return this.tickets.find(ticket => ticket.id === Number(id))
  }

  // One adult is always on the booking; every other ticket can go to zero.
  minimum(id) {
    return Number(id) === this.adult?.id ? 1 : 0
  }

  get maxGuests() {
    return this.options[this.mode].max_guests ?? Infinity
  }

  get partySize() {
    return Object.values(this.guests).reduce((sum, count) => sum + count, 0)
  }

  get amount() {
    if (this.mode === "private") return this.privateTier.price_cents
    return this.tickets.reduce((sum, ticket) => sum + this.guests[ticket.id] * ticket.price_cents, 0)
  }

  // Private prices go by party size: the first tier the party fits. Steppers stop at the largest.
  get privateTier() {
    const tiers = this.options.private.tiers
    return tiers.find(tier => tier.max_guests == null || tier.max_guests >= this.partySize) ?? tiers.at(-1)
  }

  get privatePriceLabel() {
    const [first, ...rest] = this.options.private.tiers
    return priceHeadline(rest.length ? "From" : "", first.price_cents, "per group")
  }

  get departures() {
    return this.options.group.departures
  }

  // Every day a private tour can be asked for, first to last, built once.
  get privateDays() {
    if (!this._privateDays) {
      const { first_date, last_date } = this.options.private
      this._privateDays = []
      for (let day = parseDate(first_date); formatDate(day) <= last_date; day = new Date(day.getFullYear(), day.getMonth(), day.getDate() + 1)) {
        this._privateDays.push(formatDate(day))
      }
    }
    return this._privateDays
  }

  // Too close to now: earliest is the booking cutoff as Rome wall-clock "YYYY-MM-DDTHH:MM", which sorts as text.
  get timeTooSoon() {
    return Boolean(this.date && this.time) && `${formatDate(this.date)}T${this.time}` <= this.options.private.earliest
  }

  get canBook() {
    return this.mode === "group" ? Boolean(this.departure) : Boolean(this.date && this.time) && !this.timeTooSoon
  }

  departuresOn(date) {
    return (date && this.departures[formatDate(date)]) || []
  }

  // A private departure is one slot for the whole party.
  fits(departure) {
    return departure.seats_left >= (this.mode === "group" ? this.partySize : 1)
  }
}

function parseDate(string) {
  const [year, month, day] = string.split("-").map(Number)
  return new Date(year, month - 1, day)
}

function formatDate(date) {
  return [date.getFullYear(), date.getMonth() + 1, date.getDate()].map(n => String(n).padStart(2, "0")).join("-")
}

function firstOfMonth(date) {
  return new Date(date.getFullYear(), date.getMonth(), 1)
}

function sameDay(a, b) {
  return formatDate(a) === formatDate(b)
}

function money(cents) {
  const fraction = cents % 100 ? 2 : 0
  return `€${(cents / 100).toLocaleString("en-US", { minimumFractionDigits: fraction, maximumFractionDigits: fraction })}`
}

// "From €95 per guest", the price set large.
function priceHeadline(before, cents, after) {
  return `${before} <span class="font-serif text-[32px] leading-none font-medium text-ink">${money(cents)}</span> ${after}`
}

// "14:30" => "2:30 PM", as the group start times read.
function clockTime(time) {
  const [hours, minutes] = time.split(":").map(Number)
  return `${hours % 12 || 12}:${String(minutes).padStart(2, "0")} ${hours < 12 ? "AM" : "PM"}`
}

function plural(count, word) {
  return `${count} ${word}${count === 1 ? "" : "s"}`
}
