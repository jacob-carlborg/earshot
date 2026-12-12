require "rack"

class Earshot::FeedEndpoint
  HEADERS = {"content-type" => "application/rss+xml; charset=utf-8"}.freeze

  def initialize(catalog:, artwork_cache:)
    @catalog = catalog
    @artwork_cache = artwork_cache
  end

  def call(env)
    request = Rack::Request.new(env)
    show = catalog.show(Earshot::FeedPath.directory(request.path_info))
    return Earshot::NotFound.response unless show

    [200, HEADERS.dup, [render(show, request.base_url)]]
  end

  private

  attr_reader :catalog
  attr_reader :artwork_cache

  def render(show, base_url)
    episodes = catalog.episodes(show)
    Earshot::Feed.new(show:, episodes:, base_url:, artwork_cache:).render
  end
end
