class ToursController < ApplicationController
  MORE_TOURS = 3

  def show
    @tour = Tour.published.with_attached_photos.includes(:route_stops, :inclusions, :tour_facts, :tour_faqs, :ticket_types, :reviews,
                          planning_articles: :article)
                .find_by!(slug: params[:slug])
    ticket_types = @tour.ticket_types.to_a
    # The booking card sells group tickets priced from an adult ticket, a private option, or both.
    @group_tickets = ticket_types.select(&:kind_group?)
    @group_tickets = [] unless @group_tickets.any?(&:adult?)
    @private_tickets = @tour.private_tickets
    if @group_tickets.any? || @private_tickets.any?
      @booking_options = booking_options(@tour, @group_tickets, @private_tickets)
      @booking_options[:party] = party_from_params if params[:guests].present?
    end
  end

  # Thank-you page after a booking. The token is the booking's signed id, see BookingsController.
  def booked
    @booking = Booking.includes(:departure, tour: [ :tour_facts, { photos_attachments: :blob } ])
                      .find_signed(params[:token], purpose: :confirmation)
    return redirect_to tour_path(params[:slug]) unless @booking&.tour&.slug == params[:slug]

    @tour = @booking.tour
    @departure = @booking.departure
    @more_tours = more_tours(@tour)
  end

  private
    # The party picked on the home page (?guests= is the whole party, ?children= how many of them are children),
    # which the booking card starts with. Bounds as PagesController's; the card clamps it to the tour's own limits.
    def party_from_params
      guests = params[:guests].to_i.clamp(1, PagesController::MAX_GROUP_SIZE)
      { guests:, children: params[:children].to_i.clamp(0, guests - 1) }
    end

    # Everything the booking card needs: ticket prices per kind the tour sells, the bookable group departures
    # grouped by Rome date, and the days a private tour can be asked for. Private tours have no set start times:
    # any day from the booking cutoff to a year ahead, at the guest's own time, no earlier than `earliest`
    # (Rome wall-clock time, compared as text in the browser). Party-size checks against seats_left happen in
    # the browser and again in Bookings::Create.
    # `guests` are the steppers: the group tickets, or a single "Guest" for a private-only tour.
    def booking_options(tour, group_tickets, private_tickets)
      departures = tour.departures.bookable.for_kind("group").chronological.group_by(&:kind)
      guests = group_tickets.map { |ticket| { id: ticket.id, name: ticket.name, ages: ticket.age_label, price_cents: ticket.price_cents, adult: ticket.adult? } }
      guests = [ { id: 0, name: "Guest", ages: nil, price_cents: 0, adult: true } ] if guests.empty?

      options = { tour_id: tour.id, guests: guests }
      if group_tickets.any?
        options[:group] = {
          max_guests: departures.fetch("group", []).map(&:capacity).max || 1,
          departures: departure_days(departures["group"])
        }
      end
      if private_tickets.any?
        options[:private] = {
          tiers: private_tickets.map { |ticket| { ticket_id: ticket.id, max_guests: ticket.max_guests, price_cents: ticket.price_cents } },
          max_guests: private_tickets.last.max_guests,
          first_date: Departure.booking_cutoff.to_date.iso8601,
          last_date: Departure::PRIVATE_BOOKING_HORIZON.from_now.to_date.iso8601,
          earliest: Departure.booking_cutoff.strftime("%Y-%m-%dT%H:%M")
        }
      end
      options
    end

    def departure_days(departures)
      Array(departures).group_by { |departure| departure.starts_at.to_date.iso8601 }.transform_values do |day|
        day.map { |departure| { id: departure.id, time: departure.starts_at.strftime("%-l:%M %p"), seats_left: departure.seats_left } }
      end
    end

    # Other tours in the same region first, then the rest of the catalogue.
    def more_tours(tour)
      Tour.published.where.not(id: tour.id).with_attached_photos.includes(:ticket_types)
          .in_order_of(:region, [ tour.region ], filter: false).by_code.limit(MORE_TOURS)
    end
end
