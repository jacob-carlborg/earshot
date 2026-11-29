require "rack"

class Earshot::FeedEndpoint
  HEADERS = { "content-type" => "application/rss+xml; charset=utf-8" }.freeze

  def initialize(catalog:)
    @catalog = catalog
  end

  def call(env)
    request = Rack::Request.new(env)
    show = catalog.show(Earshot::FeedPath.directory(request.path_info))
    return Earshot::NotFound.response unless show

    [200, HEADERS.dup, [render(show, request.base_url)]]
  end

  private

  attr_reader :catalog

  def render(show, base_url)
    episodes = catalog.episodes(show)
    Earshot::Feed.new(show:, episodes:, base_url:).render
  end
end
