module ApplicationHelper
  # Photo heroes sit inside the content column as rounded panels rather than running edge to edge; wrap the hero
  # section in a div with this class and give the section `overflow-hidden` and PANEL_RADIUS. The footer matches.
  INSET_PANEL = "mx-auto w-full max-w-[1180px] px-3 sm:px-6".freeze
  PANEL_RADIUS = "rounded-[20px] md:rounded-[24px]".freeze

  def inset_hero_class = "#{INSET_PANEL} pt-3 sm:pt-4"
end
