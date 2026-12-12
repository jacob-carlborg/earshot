require "erb"
require "time"

class Earshot::Feed
  TEMPLATE = Earshot::Template.load("feed.xml.erb")

  def initialize(show:, episodes:, base_url:, artwork_cache:)
    @show = show
    @episodes = episodes
    @base_url = base_url
    @artwork_cache = artwork_cache
  end

  def render = TEMPLATE.result(binding)

  private

  include ERB::Util

  attr_reader :show
  attr_reader :episodes
  attr_reader :base_url
  attr_reader :artwork_cache

  def audio_url(episode) = "#{base_url}/audio/#{episode.audio_filename}"

  def artwork_url(artwork)
    filename = artwork_cache.filename(artwork) or return
    "#{base_url}/artwork/#{filename}"
  end
end
