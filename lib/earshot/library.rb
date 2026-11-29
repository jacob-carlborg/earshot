class Earshot::Library
  VIDEO_EXTENSIONS = %w[
    .avi .flv .m4v .mkv .mov .mp4 .mpeg .mpg .ts .webm .wmv
  ].freeze

  def initialize(root:)
    @root = root
  end

  def shows
    videos.group_by(&:directory)
          .map { |directory, videos| Earshot::Show.new(directory:, videos:) }
          .sort_by(&:title)
  end

  def show(directory) = shows.find { it.directory == directory }

  def videos
    Dir.glob("**/*", base: root)
       .select { video?(it) }
       .map { build_video(it) }
  end

  private

  attr_reader :root

  def video?(relative_path)
    VIDEO_EXTENSIONS.include?(File.extname(relative_path).downcase) &&
      visible?(relative_path) &&
      File.file?(File.join(root, relative_path))
  end

  def visible?(relative_path)
    relative_path.split("/").none? { it.start_with?(".", "@") }
  end

  def build_video(relative_path)
    path = File.join(root, relative_path)
    stat = File.stat(path)

    Earshot::Video.new(
      path:, relative_path:, size: stat.size, modified_at: stat.mtime
    )
  end
end
