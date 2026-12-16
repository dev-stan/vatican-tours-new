require "test_helper"

class TripRequestsControllerTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  def request_params(**overrides)
    { trip_request: { name: "Maria Rossi", email: "maria@example.com", dates: "Arriving 12 May for 10 days",
                      party: "2 adults", destinations: "Rome, Florence", **overrides } }
  end

  test "a request is emailed and lands on the thank-you page, which counts a lead once" do
    assert_enqueued_emails 1 do
      post trip_requests_path, params: request_params
    end
    assert_redirected_to plan_thanks_path

    follow_redirect!
    assert_select "meta[name=robots][content=noindex]"
    assert_select "[data-analytics-event-value=generate_lead]"

    get plan_thanks_path
    assert_select "[data-analytics-event-value=generate_lead]", 0
  end

  test "a request without dates shows the form again with the error" do
    assert_no_enqueued_emails do
      post trip_requests_path, params: request_params(dates: "")
    end
    assert_response :unprocessable_entity
    assert_select "#tell-us [role=alert]", text: /Dates can’t be blank|Dates can't be blank/
    assert_select "#tell-us input[name='trip_request[name]'][value='Maria Rossi']"
  end

  test "bots that fill the honeypot are dropped quietly" do
    assert_no_enqueued_emails do
      post trip_requests_path, params: request_params(website: "spam.example")
    end
    assert_redirected_to plan_thanks_path
  end
end
