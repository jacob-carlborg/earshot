require "rack"

class Earshot::IndexEndpoint
  HEADERS = { "content-type" => "text/html; charset=utf-8" }.freeze
  PATHS = ["", "/"].freeze

  def initialize(catalog:)
    @catalog = catalog
  end

  def call(env)
    request = Rack::Request.new(env)
    return Earshot::NotFound.response unless PATHS.include?(request.path_info)

    page = Earshot::IndexPage.new(
      shows: catalog.shows, base_url: request.base_url
    )
    [200, HEADERS.dup, [page.render]]
  end

  private

  attr_reader :catalog
end
