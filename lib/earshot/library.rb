class Earshot::Library
  DEFAULT_COVER = File.expand_path("../../assets/cover.jpg", __dir__)

  def initialize(
    root:, default_cover: Earshot::Picture.bundled(DEFAULT_COVER)
  )
    @root = root
    @default_cover = default_cover
  end

  def shows = listing.shows
  def show(directory) = shows.find { it.directory == directory }
  def videos = listing.videos

  private

  attr_reader :root
  attr_reader :default_cover

  def listing = Earshot::Listing.new(files:, default_cover:)

  def files
    Dir.glob("**/*", base: root)
      .select { visible?(it) }
      .filter_map { read_file(it) }
  end

  def visible?(relative_path)
    relative_path.split("/").none? { it.start_with?(".", "@") }
  end

  def read_file(relative_path)
    path = File.join(root, relative_path)
    stat = File.stat(path)
    return unless stat.file?

    Earshot::LibraryFile.new(
      path:, relative_path:, size: stat.size, modified_at: stat.mtime
    )
  rescue Errno::ENOENT
    nil
  end
end
