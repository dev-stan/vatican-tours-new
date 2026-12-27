class Avo::Resources::NewsletterIssue < Avo::BaseResource
  self.title = :edition
  self.description = "Eye for Italy, the monthly newsletter. The newest published issue is the one on /newsletter."
  self.icon = "tabler/outline/notebook"
  self.default_sort_column = :number
  self.external_link = -> { main_app.newsletter_path }

  def fields
    field :number, as: :number, sortable: true, link_to_record: true, name: "Issue", help: "Shown as “Issue #1”."
    field :month, as: :date, format: "MMMM yyyy", help: "The month the issue is for, e.g. any day in January 2027."
    field :status, as: :select, options: ::NewsletterIssue.statuses.keys.index_by(&:humanize), format_display_using: -> { value.to_s.humanize },
          help: "Only published issues appear on /newsletter; the newest one is shown."
    field :featured_until, as: :date, hide_on: :index,
          help: "The first story wears a “Featured · Until …” badge up to this day, e.g. an exhibition’s last day. Leave blank for none."
    field :stories, as: :has_many, name: "Stories"
  end
end
