module NewslettersHelper
  # "01 · Florence · Art & exhibitions": the story's number in the issue, then its label.
  def story_kicker(story, index)
    [ format("%02d", index + 1), story.label.presence ].compact.join(" · ")
  end

  # "Peter Zalewski · 17 min read"
  def story_byline(story)
    "#{story.author} · #{story.blog_post.reading_minutes} min read"
  end
end
