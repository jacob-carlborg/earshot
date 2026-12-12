class Earshot::Listing
  VIDEO_EXTENSIONS = %w[
    .avi .flv .m4v .mkv .mov .mp4 .mpeg .mpg .ts .webm .wmv
  ].freeze
  PICTURE_EXTENSIONS = %w[.jpeg .jpg .png].freeze
  COVER = "cover"

  def initialize(files:, default_cover:)
    @files = files
    @default_cover = default_cover
  end

  def videos
    @videos ||= with_extensions(VIDEO_EXTENSIONS)
      .map { Earshot::Video.new(file: it, picture: sidecars[it.stem]) }
  end

  def shows
    videos.group_by(&:directory)
      .map { |directory, videos| build_show(directory, videos) }
      .sort_by(&:title)
  end

  private

  attr_reader :files
  attr_reader :default_cover

  def with_extensions(extensions)
    files.select { extensions.include?(it.extension) }
  end

  def pictures = @pictures ||= with_extensions(PICTURE_EXTENSIONS)

  def sidecars
    @sidecars ||= pictures.to_h { [it.stem, Earshot::Picture.from(it)] }
  end

  def covers
    @covers ||= pictures
      .select { it.name.casecmp?(COVER) }
      .to_h { [it.directory, Earshot::Picture.from(it)] }
  end

  def build_show(directory, videos)
    artwork = covers.fetch(directory, default_cover)
    Earshot::Show.new(directory:, videos:, artwork:)
  end
end
