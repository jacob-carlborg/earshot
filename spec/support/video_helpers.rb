require "fileutils"

module VideoHelpers
  def build_video(relative_path: "show/episode.mkv", size: 100,
                  modified_at: Time.now - 3600)
    Earshot::Video.new(
      path: "/videos/#{relative_path}", relative_path:, size:, modified_at:
    )
  end

  def build_metadata(**attributes)
    Earshot::Metadata.new(
      title: nil, published_at: nil, duration: 60.0, description: nil,
      audio_codec: "aac", **attributes
    )
  end

  def create_file(root, relative_path, content: "data", modified_at: nil)
    path = File.join(root, relative_path)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, content)
    File.utime(modified_at, modified_at, path) if modified_at
    path
  end
end
