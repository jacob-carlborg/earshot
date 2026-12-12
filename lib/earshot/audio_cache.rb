require "fileutils"
require "json"
require "time"

class Earshot::AudioCache
  def initialize(directory:)
    @directory = directory
  end

  def cached?(video) = File.exist?(metadata_path(video))

  def store(video, metadata)
    partial = path(video, "partial.m4a")
    yield partial
    File.rename(partial, path(video, "m4a"))
    write_metadata(video, metadata)
  ensure
    FileUtils.rm_f(partial)
  end

  def episode(video)
    return unless cached?(video)

    Earshot::Episode.new(
      video:,
      metadata: read_metadata(video),
      audio_filename: File.basename(path(video, "m4a")),
      audio_size: File.size(path(video, "m4a"))
    )
  end

  def prune(videos)
    keys = videos.to_set(&:key)
    files
      .reject { keys.include?(File.basename(it).split(".").first) }
      .each { File.delete(it) }
  end

  private

  attr_reader :directory

  def files
    Dir.children(directory)
      .map { File.join(directory, it) }
      .select { File.file?(it) }
  end

  def path(video, extension) = File.join(directory, "#{video.key}.#{extension}")
  def metadata_path(video) = path(video, "json")

  def write_metadata(video, metadata)
    partial = path(video, "partial.json")
    published_at = metadata.published_at&.iso8601
    File.write(partial, JSON.generate(metadata.to_h.merge(published_at:)))
    File.rename(partial, metadata_path(video))
  end

  def read_metadata(video)
    json = File.read(metadata_path(video))
    attributes = JSON.parse(json, symbolize_names: true)
    published_at = attributes[:published_at]&.then { Time.iso8601(it) }
    Earshot::Metadata.new(**attributes, published_at:)
  end
end
