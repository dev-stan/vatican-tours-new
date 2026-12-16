require "test_helper"

class ContactMailerTest < ActionMailer::TestCase
  test "enquiry goes to the agency with the customer as reply-to" do
    mail = ContactMailer.with(name: "Maria Rossi", email: "maria@example.com", body: "Do you run tours on Sundays?").enquiry

    assert_equal [ BookingMailer.agency_email ], mail.to
    assert_equal [ "maria@example.com" ], mail.reply_to
    assert_equal "Website enquiry from Maria Rossi", mail.subject
    [ mail.html_part, mail.text_part ].map { |part| part.body.to_s }.each do |body|
      assert_includes body, "Maria Rossi"
      assert_includes body, "Do you run tours on Sundays?"
    end
  end

  test "a trip request goes to the agency with every answer" do
    mail = ContactMailer.with(name: "Maria Rossi", email: "maria@example.com", phone: "", dates: "12 May, 10 days",
                              party: "2 adults", destinations: "Rome", interests: "", hotel_budget: "€200",
                              notes: "", best_time: "Evenings").trip_request

    assert_equal [ BookingMailer.agency_email ], mail.to
    assert_equal [ "maria@example.com" ], mail.reply_to
    assert_equal "Trip planning request from Maria Rossi", mail.subject
    [ mail.html_part, mail.text_part ].map { |part| part.body.to_s }.each do |body|
      [ "12 May, 10 days", "2 adults", "€200", "Evenings" ].each { assert_includes body, _1 }
    end
  end
end
