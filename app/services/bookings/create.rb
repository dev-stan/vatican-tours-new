module Bookings
  # Books seats on a departure.
  #
  #   Bookings::Create.call(departure:, tickets: { adult.id => 2, child.id => 1 },
  #                         name:, email:, phone:)
  #
  # A private booking passes one private ticket plus `guests:`, the party size. Private tours priced by
  # party size have a ticket per size, and the booking must use the one for its party.
  #
  # Private tours have no set start times: pass `tour:` and the guest's `starts_at:` in place of `departure:`.
  # The private departure at that time is found or made, and grows if another party already asked for it,
  # as each private party gets its own guide. A manager can close it in the admin to refuse that time.
  # Returns a Result; check `success?`, then use `booking`, or `error` and `message`.
  class Create
    MESSAGES = {
      closed: "This departure is closed for booking.",
      too_late: "Bookings close 24 hours before the start time.",
      sold_out: "There are not enough seats left on this departure.",
      invalid_tickets: "Please choose valid tickets for this departure.",
      adult_required: "Group bookings need at least one adult.",
      party_too_large: "This party is too large for the private tour.",
      invalid_contact: "Please check your contact details.",
      no_start_time: "Please choose a date and starting time.",
      too_far_ahead: "Private tours can be requested up to a year ahead.",
      time_unavailable: "This starting time isn't available. Please choose another."
    }.freeze

    Result = Data.define(:booking, :error, :message) do
      def success? = error.nil?
    end

    class Refused < StandardError
      attr_reader :reason

      def initialize(reason, message = MESSAGES.fetch(reason))
        @reason = reason
        super(message)
      end
    end

    def self.call(...) = new(...).call

    def initialize(tickets:, name:, email:, departure: nil, tour: nil, starts_at: nil, phone: nil, guests: nil)
      @departure = departure
      @tour = tour
      @starts_at = starts_at
      @quantities = tickets.to_h.transform_keys(&:to_i).transform_values(&:to_i).reject { |_, qty| qty <= 0 }
      @contact = { name: name, email: email, phone: phone.presence }
      @private_party_size = guests.to_i
    end

    def call
      booking = Booking.transaction do
        # SQLite: the transaction opens as BEGIN IMMEDIATE, so this connection already holds the
        # database write lock and lock! just reloads fresh counts. On Postgres it is SELECT ... FOR UPDATE.
        # A private departure made here goes again if the booking is refused.
        on_request = @departure.nil?
        @departure ||= requested_private_departure
        @departure.lock!
        refuse!(on_request ? :time_unavailable : :closed) if @departure.status_closed?
        refuse!(:too_late) if @departure.too_late_to_book?

        lines = ticket_lines
        guests = party_size(lines)
        seats = @departure.kind_private? ? 1 : guests
        if seats > @departure.seats_left
          refuse!(:sold_out) unless on_request
          @departure.update!(capacity: @departure.seats_booked + seats)
        end

        booking = Booking.new(@contact.merge(
          tour_id: @departure.tour_id, departure: @departure, guests: guests,
          tickets: lines, total_cents: lines.sum { |line| line["quantity"] * line["unit_price_cents"] }
        ))
        refuse!(:invalid_contact, booking.errors.full_messages.to_sentence) unless booking.valid?

        # Saving takes the seats, see Booking#move_seats.
        booking.save!
        booking
      end

      BookingMailer.request_received(booking).deliver_later
      BookingMailer.agency_notification(booking).deliver_later
      Result.new(booking: booking, error: nil, message: nil)
    rescue Refused => refusal
      Result.new(booking: nil, error: refusal.reason, message: refusal.message)
    end

    private
      def refuse!(...)
        raise Refused.new(...)
      end

      def requested_private_departure
        refuse!(:no_start_time) unless @tour && @starts_at
        refuse!(:too_late) if @starts_at <= Departure.booking_cutoff
        refuse!(:too_far_ahead) if @starts_at > Departure::PRIVATE_BOOKING_HORIZON.from_now.end_of_day

        Departure.find_or_create_by!(tour: @tour, kind: "private", starts_at: @starts_at) { |departure| departure.capacity = 1 }
      end

      # Snapshot of the prices at booking time, so later price changes don't touch the booking.
      def ticket_lines
        refuse!(:invalid_tickets) if @quantities.empty? || ticket_types.size != @quantities.size

        ticket_types.map do |ticket_type|
          { "ticket_type_id" => ticket_type.id, "name" => ticket_type.name,
            "quantity" => @quantities.fetch(ticket_type.id), "unit_price_cents" => ticket_type.price_cents }
        end
      end

      # Only ticket types of this tour and this departure's kind count.
      def ticket_types
        @ticket_types ||= TicketType.where(id: @quantities.keys, tour_id: @departure.tour_id, kind: @departure.kind).ordered.to_a
      end

      def party_size(lines)
        if @departure.kind_private?
          refuse!(:invalid_tickets) unless lines.sum { |line| line["quantity"] } == 1 && @private_party_size.positive?
          # Private prices go by party size: the ticket must be the one this party pays.
          ticket = @departure.tour.private_ticket_for(@private_party_size)
          refuse!(:party_too_large) unless ticket
          refuse!(:invalid_tickets) unless ticket == ticket_types.first
          @private_party_size
        else
          refuse!(:adult_required) unless ticket_types.any?(&:adult?)
          lines.sum { |line| line["quantity"] }
        end
      end
  end
end
