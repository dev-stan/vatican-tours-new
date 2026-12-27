class Avo::Resources::NewsletterIssueStory < Avo::BaseResource
  self.visible_on_sidebar = false
  self.title = :display_title
  self.description = "The issue’s stories on /newsletter, each a blog post. The first is featured; the next seven fill the grid."
  self.icon = "tabler/outline/article"
  self.includes = [ :newsletter_issue, :blog_post ]
  self.default_sort_column = :position
  self.default_sort_direction = :asc

  def fields
    field :newsletter_issue, as: :belongs_to, name: "Issue"
    field :blog_post, as: :belongs_to, searchable: false, help: "The blog post the story links to. Its photo, author and reading time are shown."
    field :position, as: :number, help: "Lower numbers come first and set the story’s number (01, 02 …). The first is featured."
    field :label, as: :text, help: "Place and topic over the title, e.g. “Florence · Art & exhibitions”."
    field :title, as: :text, link_to_record: true, help: "Leave blank to use the blog post’s title."
    field :summary, as: :textarea, hide_on: :index, help: "One or two sentences under the title. Leave blank to use the post’s excerpt."
  end
end
