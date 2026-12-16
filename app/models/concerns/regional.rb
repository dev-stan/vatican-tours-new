# Posts filed under one of the site's regions (travel tips, blog posts), for the region filter on their list page.
# Posts about Italy as a whole have none.
module Regional
  extend ActiveSupport::Concern

  REGIONS = PagesController::REGIONS.excluding("All Regions").freeze

  included do
    validates :region, inclusion: { in: REGIONS }, allow_nil: true
    normalizes :region, with: -> { _1.presence }

    # Posts in `region`, or all of them for none.
    scope :in_region, ->(region) { region ? where(region:) : all }
  end

  class_methods do
    # The region named by a ?region= slug ("rome-day-trips"), or nil.
    def region_for(param) = REGIONS.find { _1.parameterize == param }
  end
end
