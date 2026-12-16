# Rich text (post bodies) is sanitized as it's shown. Keep the attributes our photo partial
# (app/views/active_storage/blobs/_blob.html.erb) adds so photos lower down the page load lazily.
Rails.application.config.after_initialize do
  ActionText::ContentHelper.allowed_attributes =
    Rails::HTML5::SafeListSanitizer.allowed_attributes + ActionText::Attachment::ATTRIBUTES + %w[loading decoding]
end
