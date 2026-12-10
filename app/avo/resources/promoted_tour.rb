class Avo::Resources::PromotedTour < Avo::BaseResource
  self.visible_on_sidebar = false
  self.icon = "tabler/outline/ticket"
  self.title = :button_label
  self.includes = [ :tour ]
  self.default_sort_column = :position
  self.default_sort_direction = :asc

  def fields
    field :post, as: :belongs_to, polymorphic_as: :post, types: [ ::BlogPost, ::TravelTip, ::NewsletterArticle ]
    field :tour, as: :belongs_to, help: "Only published tours get a button."
    field :label, as: :text, name: "Button text", help: "Leave blank for “Book <tour title>”. Not used by newsletter tour cards."
    field :subtitle, as: :text, name: "Card subtitle", help: "Tour cards only: the line under the title, e.g. “Adds the Vatican Gardens”."
    field :hours, as: :number, step: 0.5, name: "Card hours",
      help: "Fill in to show the post's tours as cards with a time bar (e.g. 2.5) instead of buttons. The button text becomes the card title."
    field :badge, as: :text, name: "Card badge", help: "Tour cards only: e.g. “Most complete”. A card with a badge is highlighted in navy."
    field :position, as: :number, help: "Lower numbers come first. The first button is the main, filled one; newsletter cards run left to right."
  end
end
