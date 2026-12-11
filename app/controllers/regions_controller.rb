class RegionsController < ApplicationController
  def show
    @page = RegionPage.find(params[:slug])
    @tours = Tour.published.where(region: @page.region).with_attached_photos.includes(:ticket_types, :reviews).by_code.to_a
    @groups = @page.groups(@tours)
    # /vatican-tours lists every tour in one grid, in group order; /vatican-tours/old shows the groups with titles.
    @grouped = params[:grouped].present?
    # The best review from each of the first tours that have one.
    @reviews = @tours.filter_map { |tour| tour.reviews.max_by(&:rating) }.first(3)
    @review_count = @tours.sum(&:display_review_count)
    @guests = params[:guests].to_i.clamp(1, PagesController::MAX_GROUP_SIZE)
    @children = params[:children].to_i.clamp(0, @guests - 1)
    advice = PagesController::GUIDE_ADVICE
    @advice_region = advice.key?(@page.region) ? @page.region : "All Regions"
    @guide_advice = advice.slice(@advice_region)
  end
end
