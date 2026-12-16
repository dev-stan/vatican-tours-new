class TripRequestsController < ApplicationController
  def create
    @trip_request = TripRequest.new(trip_request_params)

    if @trip_request.spam?
      redirect_to plan_thanks_path, status: :see_other
    elsif @trip_request.valid?
      ContactMailer.with(**@trip_request.to_h).trip_request.deliver_later
      # Read once by the thank-you page, so a reload doesn't count a second lead.
      flash[:lead] = true
      redirect_to plan_thanks_path, status: :see_other
    else
      render "pages/plan", status: :unprocessable_entity
    end
  end

  # noindex, and left out of the sitemap.
  def thanks
  end

  private
    def trip_request_params
      params.expect(trip_request: [ :name, :email, :phone, :dates, :website, *TripRequest::DETAILS.keys ])
    end
end
