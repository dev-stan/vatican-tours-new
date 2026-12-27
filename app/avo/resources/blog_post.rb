class Avo::Resources::BlogPost < Avo::BaseResource
  include Avo::PostResource
  self.icon = "tabler/outline/article"

  def fields
    post_fields section: "the blog", path: "/blog"
    region_field section: "the blog"
    field :author_name, as: :text, hide_on: :index, name: "Author",
          help: "Shown under the title as “By …” and given to Google as the author, e.g. “Bianca Foscari”. Leave blank for none."
    field :author_role, as: :text, hide_on: :index, name: "Author's role",
          help: "Follows the name after a comma, e.g. “a licensed guide in Venice”."
    field :inspired_by, as: :textarea, hide_on: :index, name: "Inspired by",
          help: "An italic line under the byline crediting what the post grew out of. May hold a link, e.g. " \
                "This post was inspired by &lt;a href=\"https://…\"&gt;an article published by BBC Travel&lt;/a&gt;."
    field :topics, as: :text, hide_on: :index,
          help: "Shown after the region above the title, e.g. “Papal audience, Planning ahead”. Separate them with commas."
    field :hero_image_caption, as: :text, hide_on: :index, help: "A line under the title about the hero photo."
    field :faqs, as: :key_value, name: "FAQs", key_label: "Question", value_label: "Answer", action_text: "Add a question",
          help: "Listed under the story, and given to Google as FAQs."
    field :cta_heading, as: :text, hide_on: :index, name: "Call to action heading",
          help: "The dark box after the story, e.g. “Let us handle your papal audience tickets”. Leave blank for none: the booking buttons show instead."
    field :cta_text, as: :textarea, hide_on: :index, name: "Call to action text"
    field :cta_links, as: :key_value, name: "Call to action buttons", key_label: "Label", value_label: "Link",
          action_text: "Add a button", help: "The first is the main button. Links can be paths on this site, e.g. /contact."
    field :newsletter_heading, as: :text, hide_on: :index,
          help: "The newsletter box under the story. Leave blank for “Stay close to Italy”."
    field :newsletter_text, as: :textarea, hide_on: :index
    field :footnote, as: :textarea, hide_on: :index, help: "Small print at the end, e.g. a disclaimer or where the facts come from. May hold links (&lt;a href=\"…\"&gt;…&lt;/a&gt;)."
    field :travel_tip, as: :belongs_to, name: "Travel Advisor guide", searchable: false,
          help: "The guide this post supports. The post links up to it, and the guide lists the post once it's live."
    field :promoted_tours, as: :has_many, name: "Booking buttons"
  end
end
