class Avo::Resources::UsefulLink < Avo::BaseResource
  self.visible_on_sidebar = false
  self.title = :label
  self.description = "Links under \"Useful links\" on the tour page."
  self.icon = "tabler/outline/link"
  self.includes = [ :tour ]
  self.default_sort_column = :position
  self.default_sort_direction = :asc

  def fields
    field :tour, as: :belongs_to
    field :label, as: :text, link_to_record: true
    field :url, as: :text, name: "URL", help: "A page on this site, e.g. /tours/tivoli-and-hadrians-villa, or a full https:// address (opens in a new tab)."
    field :position, as: :number, help: "Lower numbers are listed first."
  end
end
