class Avo::Resources::RouteStop < Avo::BaseResource
  self.visible_on_sidebar = false
  self.description = "Stops under \"What you’ll see on the route\" on the tour page, numbered in order."
  self.icon = "tabler/outline/route"
  self.includes = [ :tour ]
  self.default_sort_column = :position
  self.default_sort_direction = :asc

  def fields
    field :tour, as: :belongs_to
    field :title, as: :text, link_to_record: true
    field :body, as: :textarea
    field :position, as: :number, help: "Lower numbers are listed first."
  end
end
