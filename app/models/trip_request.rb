# The "Tell us about your trip" form on the plan-your-trip page. Not stored: it is emailed to the agency, who reply
# from their inbox and book the free call.
class TripRequest
  include ActiveModel::Model
  include ActiveModel::Attributes

  # The optional questions, in the order the form and the email show them.
  DETAILS = {
    party: "Party",
    destinations: "Where to",
    interests: "Loves",
    hotel_budget: "Hotel budget per night",
    notes: "Anything else",
    best_time: "Best time to call"
  }.freeze

  attribute :name, :string
  attribute :email, :string
  attribute :phone, :string
  attribute :dates, :string
  DETAILS.each_key { attribute _1, :string }
  # Hidden from people; bots that fill every field land here and are silently dropped.
  attribute :website, :string

  validates :name, presence: true, length: { maximum: 100 }
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :dates, presence: true, length: { maximum: 500 }
  validates :phone, :best_time, :hotel_budget, length: { maximum: 200 }
  validates :party, :destinations, :interests, :notes, length: { maximum: 2000 }

  def email = super&.strip&.downcase

  def spam? = website.present?

  # Plain values for the mailer, so the job can serialize them.
  def to_h = attributes.except("website").transform_values { _1.to_s.strip }.symbolize_keys
end
