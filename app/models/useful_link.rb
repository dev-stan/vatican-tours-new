# A link under "Useful links" on the tour page: a path on this site (/tours/…) or a full https:// address.
class UsefulLink < ApplicationRecord
  belongs_to :tour

  normalizes :url, with: ->(url) { url.strip }

  validates :label, :url, presence: true
  validates :url, format: { with: %r{\A(/|https?://)\S*\z}, message: "must start with / or http(s)://" }, allow_blank: true
  validates :position, numericality: { only_integer: true }

  def external? = url.start_with?("http")
end
