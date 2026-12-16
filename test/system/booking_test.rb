require "application_system_test_case"

class BookingTest < ApplicationSystemTestCase
  include ActionMailer::TestHelper

  # Scoped to the card: the footer has a newsletter email field too.
  def fill_in_details
    within "aside" do
      click_on "Book Now"
      fill_in "Full name", with: "Ann Smith"
      fill_in "Email", with: "ann@example.com"
      fill_in "Phone", with: "+1 555 0100"
    end
  end

  test "booking a group tour from the tour page" do
    visit tour_path(tours(:ancient_rome))
    assert_no_field "Full name"
    fill_in_details

    assert_enqueued_emails 2 do
      click_on "Request Booking · €130"
      assert_text "Thank You"
    end

    booking = Booking.last
    assert_equal departures(:group_open), booking.departure
    assert_current_path booked_tour_path(booking.tour, booking.signed_id(purpose: :confirmation))
    assert_text booking.reference
    assert_text "2 adults"
  end

  test "a refusal from the server shows in the booking card" do
    visit tour_path(tours(:ancient_rome))
    fill_in_details
    departures(:group_open).update!(status: "closed")

    click_on "Request Booking · €130"
    assert_text "This departure is closed for booking."
    assert_current_path tour_path(tours(:ancient_rome))
    assert_button "Request Booking · €130"
  end

  test "times without room for the party are disabled" do
    visit tour_path(tours(:ancient_rome))
    find("button[aria-label='Add one adult']").click

    assert_button "9:00 AM"
    assert_button "10:30 AM Only 2 left", disabled: true
  end

  test "requesting a private tour on any day at the guest's own starting time" do
    Departure.where(kind: "private").delete_all
    visit tour_path(tours(:ancient_rome))
    within("aside") { click_on "Private" }

    assert_no_text "Start time"
    assert_button "Book Now", disabled: true

    # Any day is open, not just ones with departures.
    date = 10.days.from_now.to_date
    find("[data-booking-target=dateToggle]").click
    click_on "Next month" if date.month != Date.current.month
    find("button[data-date='#{date.iso8601}']").click

    time = find_field("Choose your starting time")
    execute_script("arguments[0].value = '14:30'; arguments[0].dispatchEvent(new Event('input', { bubbles: true }))", time)
    fill_in_details

    assert_enqueued_emails 2 do
      click_on "Request Booking · €390"
      assert_text "Thank You"
    end

    booking = Booking.last
    assert booking.departure.kind_private?
    assert_equal Time.zone.local(date.year, date.month, date.day, 14, 30), booking.departure.starts_at
    assert_text "2:30 PM"
  end
end
