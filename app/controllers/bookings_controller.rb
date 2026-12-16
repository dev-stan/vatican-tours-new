class BookingsController < ApplicationController
  # Submitted by the tour page's booking card through Turbo. On success Turbo follows the redirect to
  # the thank-you page; a refusal is streamed into the card's error line.
  # A group booking names a departure; a private one names the tour, a date and the guest's own starting time.
  def create
    if booking_params[:date].present?
      tour = Tour.published.find_by(id: booking_params[:tour_id])
      return refuse("Please choose a start time.") unless tour

      slot = { tour: tour, starts_at: requested_start }
    else
      departure = Departure.joins(:tour).merge(Tour.published).find_by(id: booking_params[:departure_id])
      return refuse("Please choose a start time.") unless departure

      slot = { departure: departure }
    end

    result = Bookings::Create.call(
      **slot, tickets: booking_params[:tickets] || {}, guests: booking_params[:guests],
      name: booking_params[:name], email: booking_params[:email], phone: booking_params[:phone]
    )

    if result.success?
      redirect_to confirmation_path(result.booking), status: :see_other
    else
      refuse(result.message)
    end
  end

  private
    def booking_params
      @booking_params ||= params.expect(booking: [ :departure_id, :tour_id, :date, :time, :guests, :name, :email, :phone, tickets: {} ])
    end

    # The private tour's date (YYYY-MM-DD) and starting time (HH:MM, 24-hour), as Rome time; nil unless both are valid.
    def requested_start
      date = Date.iso8601(booking_params[:date].to_s)
      hour, min = booking_params[:time].to_s.match(/\A([01]?\d|2[0-3]):([0-5]\d)\z/)&.captures&.map(&:to_i)
      Time.zone.local(date.year, date.month, date.day, hour, min) if hour
    rescue Date::Error
      nil
    end

    def refuse(message)
      render turbo_stream: turbo_stream.update("booking-error", message), status: :unprocessable_entity
    end

    # Signed so the page, which shows the guest's name and email, can't be reached by guessing references.
    def confirmation_path(booking)
      booked_tour_path(booking.tour, booking.signed_id(purpose: :confirmation))
    end
end
