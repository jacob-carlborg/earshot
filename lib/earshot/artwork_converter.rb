class Earshot::ArtworkConverter
  def initialize(
    catalog:, cache:, logger:, renderer: Earshot::ArtworkRenderer.new
  )
    @catalog = catalog
    @cache = cache
    @logger = logger
    @renderer = renderer
  end

  def call
    artworks = catalog.artworks.uniq(&:key)
    artworks.reject { cache.cached?(it) }.each { render(it) }
    cache.prune(artworks)
  end

  private

  attr_reader :catalog
  attr_reader :cache
  attr_reader :logger
  attr_reader :renderer

  def render(artwork)
    logger.info("Rendering artwork: #{artwork.path}")
    cache.store(artwork) { renderer.call(artwork:, destination: it) }
  rescue Earshot::CommandRunner::Failed, SystemCallError => e
    logger.error("Skipping artwork for #{artwork.path}: #{e.message}")
  end
end
