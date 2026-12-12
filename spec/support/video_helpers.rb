require "fileutils"

module VideoHelpers
  def build_file(relative_path: "show/episode.mkv", size: 100,
    modified_at: Time.now - 3600)
    Earshot::LibraryFile.new(
      path: "/videos/#{relative_path}", relative_path:, size:, modified_at:
    )
  end

  def build_video(picture: nil, **file_attributes)
    Earshot::Video.new(file: build_file(**file_attributes), picture:)
  end

  def build_picture(path: "/videos/show/cover.jpg")
    Earshot::Picture.new(path:, key: Digest::SHA256.hexdigest(path)[0, 24])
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
