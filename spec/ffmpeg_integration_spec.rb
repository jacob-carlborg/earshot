require "logger"
require "open3"

RSpec.describe "Extracting audio with the real ffmpeg" do
  let(:videos_root) { Dir.mktmpdir }
  let(:cache_directory) { Dir.mktmpdir }
  let(:library) { Earshot::Library.new(root: videos_root) }
  let(:cache) { Earshot::AudioCache.new(directory: cache_directory) }
  let(:artwork_directory) { Dir.mktmpdir }
  let(:artwork_cache) { Earshot::ArtworkCache.new(directory: artwork_directory) }

  after do
    [videos_root, cache_directory, artwork_directory]
      .each { FileUtils.remove_entry(it) }
  end

  def ffmpeg(*arguments)
    _, error, status = Open3.capture3("ffmpeg", "-v", "error", *arguments)
    raise error unless status.success?
  end

  def create_video(relative_path, audio_codec: "aac")
    path = File.join(videos_root, relative_path)
    FileUtils.mkdir_p(File.dirname(path))
    ffmpeg(
      "-f", "lavfi", "-i", "testsrc=duration=2:size=64x48",
      "-f", "lavfi", "-i", "sine=duration=2", "-c:v", "libx264",
      "-c:a", audio_codec, "-metadata", "title=Real title",
      "-metadata", "DATE=2026:11:05 14:35:31", "-shortest", path
    )
    File.utime(Time.now - 600, Time.now - 600, path)
  end

  def convert
    Earshot::Converter.new(library:, cache:, logger: Logger.new(nil)).call
  end

  def render_artwork
    catalog = Earshot::Catalog.new(library:, cache:)
    Earshot::ArtworkConverter.new(
      catalog:, cache: artwork_cache, logger: Logger.new(nil)
    ).call
  end

  def dimensions(artwork)
    path = File.join(artwork_directory, artwork_cache.filename(artwork))
    output, _status = Open3.capture2(
      "ffprobe", "-v", "error", "-show_entries", "stream=codec_name,width,height",
      "-of", "csv=p=0", path
    )
    output.strip
  end

  %w[aac libopus].each do |audio_codec|
    it "turns an MKV with #{audio_codec} audio into an episode" do
      create_video("show/episode.mkv", audio_codec:)

      convert

      expect(cache.episode(library.videos.first)).to have_attributes(
        title: "Real title",
        published_at: Time.new(2026, 11, 5, 14, 35, 31),
        duration: 2,
        audio_size: be > 1000
      )
    end
  end

  it "skips files ffmpeg can't read" do
    create_file(videos_root, "show/broken.mkv", modified_at: Time.now - 600)

    convert

    expect(cache).not_to be_cached(library.videos.first)
  end

  it "renders square artwork from frames and pictures", :aggregate_failures do
    create_video("show/episode.mkv")
    ffmpeg(
      "-f", "lavfi", "-i", "testsrc=size=80x60", "-frames:v", "1",
      File.join(videos_root, "show/cover.png")
    )

    convert
    render_artwork

    show = library.shows.first
    episode = Earshot::Catalog.new(library:, cache:).episodes(show).first
    expect(dimensions(show.artwork)).to eq("mjpeg,1400,1400")
    expect(dimensions(episode.artwork)).to eq("mjpeg,1400,1400")
  end
end
