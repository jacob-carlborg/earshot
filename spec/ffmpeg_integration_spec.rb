require "logger"
require "open3"

RSpec.describe "Extracting audio with the real ffmpeg" do
  let(:videos_root) { Dir.mktmpdir }
  let(:cache_directory) { Dir.mktmpdir }
  let(:library) { Earshot::Library.new(root: videos_root) }
  let(:cache) { Earshot::AudioCache.new(directory: cache_directory) }

  after { [videos_root, cache_directory].each { FileUtils.remove_entry(it) } }

  def create_video(relative_path, audio_codec:)
    path = File.join(videos_root, relative_path)
    FileUtils.mkdir_p(File.dirname(path))
    _, error, status = Open3.capture3(
      "ffmpeg", "-v", "error", "-f", "lavfi", "-i", "testsrc=duration=2:size=64x64",
      "-f", "lavfi", "-i", "sine=duration=2", "-c:v", "libx264",
      "-c:a", audio_codec, "-metadata", "title=Real title",
      "-metadata", "DATE=2026:11:05 14:35:31", "-shortest", path
    )
    raise error unless status.success?

    File.utime(Time.now - 600, Time.now - 600, path)
  end

  def convert
    Earshot::Converter.new(library:, cache:, logger: Logger.new(nil)).call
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
end
