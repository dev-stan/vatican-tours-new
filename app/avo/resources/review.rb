class Avo::Resources::Review < Avo::BaseResource
  self.visible_on_sidebar = false
  self.title = :author_name
  self.description = "Reviews under \"What travellers say\" on the tour page. The first one is also quoted beside the booking button."
  self.icon = "tabler/outline/star"
  self.includes = [ :tour ]
  self.default_sort_column = :position
  self.default_sort_direction = :asc

  def fields
    field :tour, as: :belongs_to
    field :author_name, as: :text, link_to_record: true, name: "Name", help: "As the traveller signed it, e.g. Luke & Ann."
    field :author_origin, as: :text, name: "From", help: "e.g. Chicago, USA."
    field :rating, as: :select, options: (1..5).to_a.reverse.index_by { |stars| "★" * stars }, help: "Stars, 1 to 5."
    field :body, as: :textarea, name: "Review"
    field :reviewed_on, as: :date, name: "Date", help: "Shown as month and year."
    field :source, as: :text, help: "Where the review came from, e.g. Google, Tripadvisor or Own bookings."
    field :position, as: :number, help: "Lower numbers are listed first. The first three show on the page."
  end
end
