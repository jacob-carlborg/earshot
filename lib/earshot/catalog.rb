class Earshot::Catalog
  def initialize(library:, cache:)
    @library = library
    @cache = cache
  end

  def shows = library.shows
  def show(directory) = library.show(directory)

  def episodes(show)
    show.videos
      .filter_map { cache.episode(it) }
      .sort_by(&:published_at)
      .reverse
  end

  def artworks
    shows.flat_map { [it.artwork, *episodes(it).map(&:artwork)] }
  end

  private

  attr_reader :library
  attr_reader :cache
end
