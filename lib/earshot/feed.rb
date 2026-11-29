require "erb"
require "time"

class Earshot::Feed
  TEMPLATE = Earshot::Template.load("feed.xml.erb")

  def initialize(show:, episodes:, base_url:)
    @show = show
    @episodes = episodes
    @base_url = base_url
  end

  def render = TEMPLATE.result(binding)

  private

  include ERB::Util

  attr_reader :show
  attr_reader :episodes
  attr_reader :base_url

  def audio_url(episode) = "#{base_url}/audio/#{episode.audio_filename}"
end
