class Avo::Resources::TourFaq < Avo::BaseResource
  self.visible_on_sidebar = false
  self.title = :question
  self.description = "Frequently asked questions on the tour page. A question without an answer isn't shown."
  self.icon = "tabler/outline/help-circle"
  self.includes = [ :tour ]
  self.default_sort_column = :position
  self.default_sort_direction = :asc

  def fields
    field :tour, as: :belongs_to
    field :question, as: :text, link_to_record: true
    field :answer, as: :textarea, help: "Leave a blank line between paragraphs. Without an answer the question stays off the page."
    field :position, as: :number, help: "Lower numbers are listed first."
  end
end
