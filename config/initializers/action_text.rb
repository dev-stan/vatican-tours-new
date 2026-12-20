# Rich text (post bodies) is sanitized as it's shown. Keep the attributes our photo partial
# (app/views/active_storage/blobs/_blob.html.erb) adds so photos lower down the page load lazily, at a size to suit the screen.
# Also keep ids, so a story can link to its own sections (e.g. <a href="#palestrina"> to <h2 id="palestrina">), and
# target and rel, so a link to another site can open in a new tab (<a target="_blank" rel="noopener">).
# Tables are allowed too, for a story's facts box (e.g. dates, hours and prices: <table class="facts">), with scope on
# their row headings. Avo's editor (Trix) can't edit a table: change one in the migration or console.
Rails.application.config.after_initialize do
  ActionText::ContentHelper.allowed_tags =
    Rails::HTML5::SafeListSanitizer.allowed_tags + [ ActionText::Attachment.tag_name, "figure", "figcaption" ] +
    %w[table thead tbody tr th td]
  ActionText::ContentHelper.allowed_attributes =
    Rails::HTML5::SafeListSanitizer.allowed_attributes + ActionText::Attachment::ATTRIBUTES + %w[loading decoding srcset sizes id target rel scope]
end
