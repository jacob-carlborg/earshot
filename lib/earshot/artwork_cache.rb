require "fileutils"

class Earshot::ArtworkCache
  attr_reader :directory

  def initialize(directory:)
    @directory = directory
  end

  def cached?(artwork) = File.exist?(path(artwork, "jpg"))

  def filename(artwork)
    File.basename(path(artwork, "jpg")) if cached?(artwork)
  end

  def store(artwork)
    partial = path(artwork, "partial.jpg")
    yield partial
    File.rename(partial, path(artwork, "jpg"))
  ensure
    FileUtils.rm_f(partial)
  end

  def prune(artworks)
    keys = artworks.to_set(&:key)
    files
      .reject { keys.include?(File.basename(it).split(".").first) }
      .each { File.delete(it) }
  end

  private

  def files
    Dir.children(directory)
      .map { File.join(directory, it) }
      .select { File.file?(it) }
  end

  def path(artwork, extension)
    File.join(directory, "#{artwork.key}.#{extension}")
  end
end
