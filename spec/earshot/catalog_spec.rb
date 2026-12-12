RSpec.describe Earshot::Catalog do
  subject(:catalog) { described_class.new(library:, cache:) }

  let(:root) { Dir.mktmpdir }
  let(:cache_directory) { Dir.mktmpdir }
  let(:default_cover) { build_picture(path: "/app/cover.jpg") }
  let(:library) { Earshot::Library.new(root:, default_cover:) }
  let(:cache) { Earshot::AudioCache.new(directory: cache_directory) }

  after { [root, cache_directory].each { FileUtils.remove_entry(it) } }

  it "lists the artwork of every show and converted episode" do
    create_file(root, "talks/converted.mkv")
    create_file(root, "talks/pending.mkv")
    converted = library.videos.find { it.relative_path.end_with?("converted.mkv") }
    cache.store(converted, build_metadata(duration: 10.0)) { File.write(it, "a") }

    expect(catalog.artworks).to contain_exactly(
      default_cover, Earshot::VideoFrame.new(video: converted, duration: 10.0)
    )
  end
end
