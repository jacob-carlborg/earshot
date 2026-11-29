require "erb"

class Earshot::IndexPage
  TEMPLATE = Earshot::Template.load("index.html.erb")

  def initialize(shows:, base_url:)
    @shows = shows
    @base_url = base_url
  end

  def render = TEMPLATE.result(binding)

  private

  include ERB::Util

  attr_reader :shows
  attr_reader :base_url

  def feed_url(show) = base_url + Earshot::FeedPath.for(show)
  def subscribe_url(show) = feed_url(show).sub(/\Ahttps?/, "podcast")
end
