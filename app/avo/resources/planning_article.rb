class Avo::Resources::PlanningArticle < Avo::BaseResource
  self.visible_on_sidebar = false
  self.description = "Travel Advisor guides and blog posts under \"Plan your visit\" on the tour page. Only live posts show."
  self.icon = "tabler/outline/book"
  self.includes = [ :tour, :article ]
  self.default_sort_column = :position
  self.default_sort_direction = :asc

  def fields
    field :tour, as: :belongs_to
    field :article, as: :belongs_to, polymorphic_as: :article, types: [ ::TravelTip, ::BlogPost ], name: "Article"
    field :position, as: :number, help: "Lower numbers come first. Up to three show."
  end
end
