require "test_helper"

class BookingsControllerTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  def book(departure: departures(:group_open), tickets: { ticket_types(:adult).id => 2, ticket_types(:infant).id => 1 }, **fields)
    post bookings_path, as: :turbo_stream, params: {
      booking: { departure_id: departure&.id, tickets: tickets, name: "Ann Smith", email: "ann@example.com", phone: "+1 555 0100", **fields }
    }
  end

  test "creates the booking, sends both emails and redirects to the thank-you page" do
    assert_difference -> { Booking.count } do
      assert_enqueued_emails 2 do
        book
      end
    end

    booking = Booking.last
    assert_equal [ 3, 130_00 ], [ booking.guests, booking.total_cents ]
    assert_redirected_to booked_tour_path(booking.tour, booking.signed_id(purpose: :confirmation))
    assert_response :see_other
  end

  test "books a private departure for the party size" do
    book(departure: departures(:private_open), tickets: { ticket_types(:private_group).id => 1 }, guests: 5)

    assert_response :see_other
    assert_equal [ 5, 390_00 ], Booking.last.values_at(:guests, :total_cents)
  end

  test "requests a private tour on any day at the guest's own starting time" do
    date = 5.days.from_now.to_date
    assert_difference -> { Departure.count } do
      book(departure: nil, tour_id: tours(:ancient_rome).id, date: date.iso8601, time: "14:45",
           tickets: { ticket_types(:private_group).id => 1 }, guests: 3)
    end

    assert_response :see_other
    booking = Booking.last
    assert booking.departure.kind_private?
    assert_equal Time.zone.local(date.year, date.month, date.day, 14, 45), booking.departure.starts_at
    assert_equal [ 3, 390_00 ], booking.values_at(:guests, :total_cents)
  end

  test "refuses a private request without a valid starting time" do
    [ "", "25:00", "noon" ].each do |time|
      assert_no_difference [ "Booking.count", "Departure.count" ] do
        book(departure: nil, tour_id: tours(:ancient_rome).id, date: 5.days.from_now.to_date.iso8601, time: time,
             tickets: { ticket_types(:private_group).id => 1 }, guests: 3)
      end
      assert_response :unprocessable_entity
      assert_match "Please choose a date and starting time.", response.body
    end
  end

  test "streams the refusal into the booking card" do
    assert_no_difference -> { Booking.count } do
      book(departure: departures(:group_nearly_full), tickets: { ticket_types(:adult).id => 3 })
    end

    assert_response :unprocessable_entity
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_match %(target="booking-error"), response.body
    assert_match "not enough seats", response.body
  end

  test "requires a phone number" do
    assert_no_difference -> { Booking.count } do
      book(phone: "")
    end
    assert_response :unprocessable_entity
    assert_match "Phone can't be blank", response.body
  end

  test "refuses a missing departure or one on an unpublished tour" do
    book(departure: nil)
    assert_response :unprocessable_entity
    assert_match "Please choose a start time.", response.body

    book(departure: departures(:draft_group_open), tickets: { ticket_types(:draft_adult).id => 1 })
    assert_response :unprocessable_entity
    assert_match "Please choose a start time.", response.body
  end

  test "refuses a booking without tickets" do
    book(tickets: nil)
    assert_response :unprocessable_entity
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end
end
