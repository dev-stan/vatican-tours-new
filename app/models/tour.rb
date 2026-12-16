class Tour < ApplicationRecord
  LANGUAGES = %w[en es fr it de pt].freeze
  TAGS = %w[self_guided with_kids wheelchair transfers day_trip cruises food_and_cooking wine active].freeze

  # Each region's accent: the tour card tint on the home page. The rest of the site uses navy only.
  REGION_COLORS = {
    "Vatican City" => "#D9CF1F", "Rome" => "#C0643A", "Rome Day Trips" => "#D4895C", "Florence" => "#6E8466",
    "Tuscany" => "#8C9150", "Umbria" => "#4F6B4A", "Emilia-Romagna and Bologna" => "#A8432F",
    "Naples, Pompeii and Amalfi Coast" => "#B38A2B",
    "Puglia and Basilicata" => "#9C6B1F", "Venice" => "#2E6BA8", "Milan and Lake Como" => "#7A6A5A", "Sicily" => "#2F7F7E"
  }.freeze
  DEFAULT_REGION_COLOR = "#93421F"
  # Card backgrounds taken from the region page mockups; other regions mix their accent with white (application.css).
  REGION_SOFT_COLORS = { "Vatican City" => "#FBF9E3", "Rome" => "#F0E7D8", "Rome Day Trips" => "#FBEDEA" }.freeze

  has_many_attached :photos
  # Photos in the order set in the admin (drag to reorder); ones uploaded since go last, oldest first.
  has_many :photos_attachments, -> { where(name: "photos").order(Arel.sql("position IS NULL, position, id")) },
           as: :record, class_name: "ActiveStorage::Attachment", inverse_of: :record, dependent: :destroy
  has_many :photos_blobs, through: :photos_attachments, class_name: "ActiveStorage::Blob", source: :blob

  has_many :highlights, -> { order(:position) }, dependent: :destroy
  has_many :inclusions, -> { order(:position) }, dependent: :destroy
  has_many :tour_facts, -> { order(:position) }, dependent: :destroy
  has_many :route_stops, -> { order(:position) }, dependent: :destroy
  has_many :tour_faqs, -> { order(:position) }, dependent: :destroy
  has_many :useful_links, -> { order(:position) }, dependent: :destroy
  has_many :reviews, -> { order(:position, :id) }, dependent: :destroy
  has_many :planning_articles, -> { order(:position, :id) }, dependent: :destroy
  has_many :ticket_types, -> { order(:position) }, dependent: :destroy
  has_many :departures, dependent: :restrict_with_error
  has_many :bookings, dependent: :restrict_with_error
  has_many :newsletter_articles, dependent: :nullify
  has_many :promoted_tours, dependent: :destroy

  enum :status, { draft: "draft", published: "published" }, validate: true
  # How the tour gets around; picks the icon on the tour card.
  enum :transport, { walking: "walking", boat: "boat", car: "car", train: "train" }, prefix: true, validate: true
  # Optional pill on the tour card photo: one of the tour's own tags, featured. The tours_badge_valid
  # check constraint enforces both rules in the database too.
  enum :badge, { wine: "wine", day_trip: "day_trip", transfers: "transfers", wheelchair: "wheelchair",
                 with_kids: "with_kids", cruises: "cruises", active: "active" }, prefix: true, validate: { allow_nil: true }

  # New tours start with a random review count from 50 to 110; change it in the admin.
  attribute :review_count, :integer, default: -> { rand(50..110) }

  normalizes :languages, :tags, with: ->(values) { Array(values).map(&:to_s).compact_blank.uniq }

  validates :title, :region, presence: true
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9]+(?:-[a-z0-9]+)*\z/ }
  validates :code, uniqueness: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :duration_minutes, numericality: { only_integer: true, greater_than: 0 }
  validates :rating, numericality: { in: 1..5 }, allow_nil: true
  # Longer ones get cut off in search results.
  validates :meta_title, length: { maximum: 60 }
  validates :meta_description, length: { maximum: 155 }
  validate :languages_are_known, :tags_are_known, :badge_is_tagged

  # Tours carrying ALL of the given tags. Tags live in a json array (SQLite has no
  # array type); on Postgres this becomes `where("tags @> ARRAY[?]::varchar[]", tags)`.
  scope :tagged_with, ->(*tags) {
    tags.flatten.compact_blank.map(&:to_s).uniq.reduce(all) do |relation, tag|
      relation.where("EXISTS (SELECT 1 FROM json_each(tours.tags) WHERE json_each.value = ?)", tag)
    end
  }
  # Ascending by tour ID (code: Vatican 100+, next region 200+, …); tours without a code go last.
  scope :by_code, -> { order(Arel.sql("tours.code IS NULL"), :code, :id) }
  # "Private Tours" / "Small Group": the tour sells tickets of that kind.
  scope :offering, ->(kind) { where(id: TicketType.where(kind: kind).select(:tour_id)) }
  # "Group size N": a group departure that can still be booked has N seats free, or (private tours having no set
  # start times) a private ticket takes a party of N. `kind` narrows it to one of the two.
  scope :with_seats_for, ->(guests, kind = nil) {
    group = where(id: Departure.bookable.for_kind("group").with_seats(guests).select(:tour_id))
    party_fits = where(id: TicketType.for_kind("private").where("max_guests IS NULL OR max_guests >= ?", guests).select(:tour_id))
    case kind.to_s
    when "group" then group
    when "private" then party_fits
    else group.or(party_fits)
    end
  }

  # Listing-page filters. Every condition is a subquery on tours.id, so no duplicates.
  # A class method, not a scope: Relation#filter is Enumerable's, so call it as Tour.filter(...).
  def self.filter(tags: [], kind: nil, group_size: nil)
    relation = published.tagged_with(*Array(tags))
    relation = relation.offering(kind) if kind.present?
    relation = relation.with_seats_for(group_size.to_i, kind) if group_size.to_i.positive?
    relation
  end

  def to_param = slug

  def region_color = REGION_COLORS.fetch(region, DEFAULT_REGION_COLOR)
  def region_soft_color = REGION_SOFT_COLORS[region]

  # The lowest price to join: the cheapest adult group ticket or the private price, optionally of one kind only.
  # Nil until the tour has prices.
  def starting_price_cents(kind = nil)
    ticket_types.select { |ticket| (kind.nil? || ticket.kind == kind) && (ticket.kind_private? || ticket.adult?) }
                .map(&:price_cents).min
  end

  # Private tickets by party size, smallest first; a private party pays the first one it fits.
  # A flat-priced private tour has just one.
  def private_tickets
    ticket_types.select(&:kind_private?).sort_by { |ticket| ticket.max_guests || Float::INFINITY }
  end

  # The private ticket a party of this size pays; nil when the party is too large.
  def private_ticket_for(guests)
    private_tickets.find { |ticket| ticket.max_guests.nil? || ticket.max_guests >= guests }
  end

  def offered_kinds
    ticket_types.map(&:kind).uniq
  end

  # The star rating under the title and in the search-result schema: the one set in the admin, or until
  # then the mean of the reviews, to one decimal. Nil with neither.
  def display_rating
    return rating.to_f if rating

    (reviews.sum(&:rating).to_f / reviews.size).round(1) if reviews.any?
  end

  # The number in "from N reviews": the one set in the admin, or until then the number of reviews on the tour.
  def display_review_count
    review_count || reviews.size
  end

  # The live articles under "Further reading", in order.
  def planning_guides
    planning_articles.select { |planning| planning.article&.live? }
  end

  # The admin's photo order: attachment ids, comma-separated, first photo first. Applied on save,
  # and the photo descriptions (one line per photo) move with their photos.
  attr_reader :photo_order

  def photo_order=(ids)
    @photo_order = ids.to_s.split(",").map(&:to_i).select(&:positive?)
  end

  before_save :apply_photo_order, if: -> { @photo_order.present? }
  after_save :save_photo_positions, if: -> { @photo_positions }

  # The alt text for the photo at `index`, from photo_alts (one line per photo, in order).
  def photo_alt(index)
    photo_alts.to_s.lines.map(&:strip)[index].presence || "#{title}, photo #{index + 1}"
  end

  private
    # Moves each photo's description line with it, then numbers the photos once the tour is saved.
    def apply_photo_order
      current = ActiveStorage::Attachment.where(record: self, name: "photos")
                                         .order(Arel.sql("position IS NULL, position, id")).ids
      order = (@photo_order & current) + (current - @photo_order)
      @photo_order = nil
      alts = photo_alts.to_s.lines.map(&:chomp)
      if order != current && alts.any?
        moved = order.map { |id| alts[current.index(id)].to_s }
        self.photo_alts = (moved + alts.drop(current.size)).join("\n").sub(/\s+\z/, "")
      end
      @photo_positions = order
    end

    def save_photo_positions
      positions, @photo_positions = @photo_positions, nil
      positions.each_with_index { |id, position| ActiveStorage::Attachment.where(id:).update_all(position:) }
      photos_attachments.reset
    end

    def languages_are_known
      unknown = languages - LANGUAGES
      errors.add(:languages, "contains unknown codes: #{unknown.join(", ")}") if unknown.any?
    end

    def tags_are_known
      unknown = tags - TAGS
      errors.add(:tags, "contains unknown tags: #{unknown.join(", ")}") if unknown.any?
    end

    def badge_is_tagged
      return if badge.nil? || tags.include?(badge)
      errors.add(:badge, "must also be ticked in Tags (#{ToursHelper::TAG_CATEGORIES.fetch(badge, badge.humanize)})")
    end
end
