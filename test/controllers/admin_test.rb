require "test_helper"

class AdminTest < ActionDispatch::IntegrationTest
  # The login from credentials, or admin / admin outside production, see config/initializers/avo.rb.
  LOGIN = Rails.application.credentials.admin&.slice(:username, :password).presence || { username: "admin", password: "admin" }
  AUTH = { "Authorization" => ActionController::HttpAuthentication::Basic.encode_credentials(LOGIN[:username], LOGIN[:password]) }

  test "the admin needs the password" do
    get "/admin/resources/bookings"
    assert_response :unauthorized

    get "/admin/resources/bookings", headers: { "Authorization" => ActionController::HttpAuthentication::Basic.encode_credentials("admin", "wrong") }
    assert_response :unauthorized
  end

  test "the admin opens on the bookings list" do
    get "/admin", headers: AUTH
    assert_redirected_to "/admin/resources/bookings"
  end

  test "every resource lists, shows and edits" do
    records = [ bookings(:confirmed), departures(:group_open), tours(:ancient_rome), ticket_types(:adult), newsletter_issues(:january),
                blog_posts(:papal_tickets), travel_tips(:meet_the_pope), promoted_tours(:guide_main), newsletter_issue_stories(:featured) ]
    records << tours(:ancient_rome).highlights.create!(title: "Palatine Hill")
    records << tours(:ancient_rome).inclusions.create!(label: "Licensed guide")
    records << tours(:ancient_rome).tour_facts.create!(label: "Bring ID", body: "Checked at the gate.")
    records << tours(:ancient_rome).route_stops.create!(title: "Behind the walls")
    records << tours(:ancient_rome).tour_faqs.create!(question: "Is this tour private?")
    records << tours(:ancient_rome).useful_links.create!(label: "Villa Lante", url: "/tours/villa-lante")
    records << tours(:ancient_rome).reviews.create!(author_name: "Luke & Ann", rating: 5, body: "A hidden gem.")
    records << tours(:ancient_rome).planning_articles.create!(article: travel_tips(:meet_the_pope))

    records.each do |record|
      base = "/admin/resources/#{record.model_name.route_key}"
      get base, headers: AUTH
      assert_response :success, "#{base} index"
      get "#{base}/#{record.to_param}", headers: AUTH
      assert_response :success, "#{base} show"
      get "#{base}/#{record.to_param}/edit", headers: AUTH
      assert_response :success, "#{base} edit"
      # Avo renders help text as HTML: a stray tag such as <title> hides every field after it.
      assert_equal 1, response.body.scan(/<title[\s>]/).size, "#{base} edit has a <title> tag outside the head"
      assert_select ".field-wrapper__help slug, .field-wrapper__help tour", false, "#{base} edit help text holds a placeholder tag"
    end
  end

  test "the tour's photos are put in order by dragging them on the edit page" do
    tour = tours(:ancient_rome)
    %w[a b].each { |name| tour.photos.attach(io: StringIO.new(name), filename: "#{name}.webp", content_type: "image/webp") }
    first, second = tour.photos_attachments.map(&:id)

    get "/admin/resources/tours/#{tour.to_param}/edit", headers: AUTH
    assert_response :success
    assert_select "photo-order input[name='tour[photo_order]'][value='#{first},#{second}']"
    assert_select "photo-order li[draggable]", 2

    patch "/admin/resources/tours/#{tour.to_param}", headers: AUTH, params: { tour: { photo_order: "#{second},#{first}" } }
    assert_equal %w[b.webp a.webp], tour.reload.photos.map { |photo| photo.filename.to_s }
  end

  test "editing a booking preselects its departure and lists only the tour's upcoming ones" do
    booking = bookings(:confirmed)
    booking.update_column :departure_id, departures(:group_past).id

    get "/admin/resources/bookings/#{booking.id}/edit", headers: AUTH
    assert_response :success
    assert_select "select[name='booking[departure_id]']" do
      assert_select "option[selected][value='#{departures(:group_past).id}']"
      assert_select "option[value='#{departures(:group_open).id}']"
      assert_select "option[value='#{departures(:food_private_open).id}']", count: 0
    end
  end

  test "the manager cancels and restores a booking, and the seats follow" do
    booking = bookings(:confirmed)
    departure = departures(:group_nearly_full)

    patch "/admin/resources/bookings/#{booking.id}", headers: AUTH, params: { booking: { status: "cancelled", notes: "Never paid" } }
    assert_response :redirect
    assert booking.reload.cancelled?
    assert_equal "Never paid", booking.notes
    assert_equal 7, departure.reload.seats_booked

    patch "/admin/resources/bookings/#{booking.id}", headers: AUTH, params: { booking: { status: "confirmed" } }
    assert booking.reload.confirmed?
    assert_equal 10, departure.reload.seats_booked
  end

  test "a booking button is added from its travel tip, which the form sends by id" do
    tip = travel_tips(:meet_the_pope)
    via = { via_record_id: tip.slug, via_relation: "post", via_relation_class: "TravelTip", via_resource_class: "Avo::Resources::TravelTip" }

    get "/admin/resources/promoted_tours/new", params: via, headers: AUTH
    assert_select "input[type=hidden][name='promoted_tour[post_id]'][value='#{tip.id}']"

    assert_difference -> { tip.promoted_tours.count } do
      post "/admin/resources/promoted_tours", headers: AUTH, params: via.merge(
        promoted_tour: { post_type: "TravelTip", post_id: tip.id, tour_id: tours(:food_tour).slug, position: 3 }
      )
    end
    assert_response :redirect
  end

  test "prices are edited in euros and stored in cents" do
    ticket = ticket_types(:adult)
    patch "/admin/resources/ticket_types/#{ticket.id}", headers: AUTH, params: { ticket_type: { price_cents: "72.50" } }
    assert_response :redirect
    assert_equal 72_50, ticket.reload.price_cents
  end
end
