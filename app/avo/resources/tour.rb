class Avo::Resources::Tour < Avo::BaseResource
  self.title = :title
  self.icon = "tabler/outline/map"
  self.attachments = [ :photos ]
  self.default_sort_column = :code
  self.default_sort_direction = :asc
  self.search = {
    query: -> {
      scope = query.where("tours.title LIKE :q OR tours.slug LIKE :q OR tours.region LIKE :q", q: "%#{q}%")
      q.strip.match?(/\A\d+\z/) ? scope.or(query.where(code: q.strip.to_i)) : scope
    }
  }
  # Tours use their slug in URLs (Tour#to_param).
  # Forms opened from a parent record send its numeric id instead, so take either.
  self.find_record_method = -> {
    id.is_a?(Array) ? query.where(slug: id).or(query.where(id:)) : query.find_by(slug: id) || query.find_by!(id: id.to_s[/\A\d+\z/])
  }
  self.external_link = -> { main_app.tour_path(record) if record.published? }

  def fields
    field :code, as: :number, name: "ID", sortable: true, help: "The tour's ID. Vatican tours are 100+."
    field :title, as: :text, link_to_record: true
    field :status, as: :select, options: ::Tour.statuses.keys.index_by(&:humanize), format_display_using: -> { value.to_s.humanize },
          help: "Only published tours appear on the site."
    field :photos, as: :files, hide_on: :index, accept: "image/*", help: "The first photo is the tour's main image."
    field :photo_order, as: :photo_order, only_on: :edit, name: "Photo order",
          help: "Drag the photos (or use the arrows) to change their order, then save. The first is the tour's main image; the photo descriptions below move with their photos."
    field :photo_alts, as: :textarea, hide_on: :index, name: "Photo descriptions",
          help: "Alt text for search engines and screen readers: one line per photo, in the same order as the photos, e.g. Roman mausoleums in the necropolis beneath St. Peter's Basilica."
    field :slug, as: :text, hide_on: :index, help: "The tour's web address: /tours/your-tour-slug. Changing it breaks old links."
    field :region, as: :select, options: PagesController::REGIONS.excluding("All Regions").index_by(&:itself)
    field :duration_minutes, as: :number, name: "Duration (minutes)"
    field :rating, as: :number, step: 0.1, min: 1, max: 5, hide_on: :index, name: "Star rating",
                   help: "Shown under the title and sent to search engines, e.g. 4.7. Leave blank to use the average of the reviews."
    field :review_count, as: :number, min: 0, hide_on: :index, name: "Review count",
                         help: "The number in \"from N reviews\" on the tour page. Leave blank to count the tour's reviews."
    field :subtitle, as: :text, hide_on: :index
    field :tagline, as: :text, hide_on: :index
    field :finer_details, as: :textarea, hide_on: :index, help: "Shown under \"About this tour\". Leave a blank line between paragraphs."
    field :meta_title, as: :text, hide_on: :index,
          help: "The title in Google results, up to 60 characters. Leave blank for \"Tour title — Vatican Tours Inc\"."
    field :meta_description, as: :textarea, hide_on: :index,
          help: "The snippet under it in Google results, up to 155 characters. Leave blank to use the subtitle."
    field :meeting_point, as: :text, hide_on: :index
    field :languages, as: :select, multiple: true, hide_on: :index,
          options: ToursHelper::LANGUAGE_NAMES.invert.slice(*ToursHelper::LANGUAGE_NAMES.values_at(*::Tour::LANGUAGES))
    field :badge, as: :select, include_blank: true, hide_on: :index, help: "Pill shown on the tour card photo. Must also be ticked in Tags.",
          options: ::Tour.badges.keys.index_by { |badge| ToursHelper::BADGE_LABELS.fetch(badge, badge.humanize) }
    field :tags, as: :select, multiple: true, hide_on: :index,
          options: ::Tour::TAGS.index_by { |tag| ToursHelper::TAG_CATEGORIES.fetch(tag, tag.humanize) }

    field :ticket_types, as: :has_many
    field :departures, as: :has_many
    field :inclusions, as: :has_many
    field :route_stops, as: :has_many, name: "What you’ll see on the route"
    field :tour_facts, as: :has_many, name: "Good to know"
    field :tour_faqs, as: :has_many, name: "FAQ"
    field :reviews, as: :has_many, name: "What travellers say"
    field :planning_articles, as: :has_many, name: "Further reading"
    field :bookings, as: :has_many
  end
end
