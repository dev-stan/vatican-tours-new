require "zlib"

# A region's landing page (/vatican-tours): copy, tour groups, FAQ and links, read from config/region_pages/*.yml.
# Add a region page by adding its file; the home page's region card links to it from then on.
class RegionPage
  DIR = Rails.root.join("config/region_pages")

  Group = Data.define(:title, :intro, :link, :tours)

  attr_reader :data

  # Read fresh in development, so copy edits show on reload; loaded once elsewhere.
  def self.all
    return load_all if Rails.env.development?

    @all ||= load_all
  end

  def self.load_all = DIR.glob("*.yml").sort.map { new(YAML.load_file(_1, symbolize_names: true)) }

  def self.slugs = all.map(&:slug)

  def self.find(slug) = all.find { _1.slug == slug } || raise(ActiveRecord::RecordNotFound, "no region page #{slug}")

  def self.for_region(region) = all.find { _1.region == region }

  def initialize(data)
    @data = data
  end

  def slug = data.fetch(:slug)
  def region = data.fetch(:region)
  def to_param = slug

  def [](key) = data[key]

  def fetch(key, ...) = data.fetch(key, ...)

  # The page's tours in its groups, by tour code; tours in no group are listed last under "More <region> tours".
  def groups(tours)
    by_code = tours.index_by(&:code)
    listed = data.fetch(:groups, []).map do |group|
      Group.new(title: group[:title], intro: group[:intro], link: group[:link], tours: group[:tours].filter_map { by_code[_1] })
    end
    rest = tours - listed.flat_map(&:tours)
    listed << Group.new(title: "More #{region} tours", intro: nil, link: nil, tours: rest) if rest.any?
    listed.reject { _1.tours.empty? }
  end

  # The headline rating: a fixed figure from 4.5 to 4.8, the same on every visit.
  def rating = (Random.new(Zlib.crc32(slug)).rand(45..48) / 10.0)
end
