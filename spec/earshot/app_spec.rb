RSpec.describe Earshot::App do
  let(:videos_root) { Dir.mktmpdir }
  let(:cache_directory) { Dir.mktmpdir }
  let(:artwork_directory) { Dir.mktmpdir }
  let(:library) { Earshot::Library.new(root: videos_root) }
  let(:cache) { Earshot::AudioCache.new(directory: cache_directory) }
  let(:artwork_cache) { Earshot::ArtworkCache.new(directory: artwork_directory) }
  let(:request) do
    app = described_class.build(
      catalog: Earshot::Catalog.new(library:, cache:),
      artwork_cache:,
      audio_directory: cache_directory,
      logger: Logger.new(log)
    )
    Rack::MockRequest.new(app)
  end
  let(:log) { StringIO.new }

  before do
    create_file(videos_root, "My Talks/converted.mkv")
    create_file(videos_root, "My Talks/pending.mkv")
    video = library.videos.find { it.relative_path.end_with?("converted.mkv") }
    cache.store(video, build_metadata(title: "Converted")) do
      File.write(it, "0123456789")
    end
  end

  after do
    [videos_root, cache_directory, artwork_directory]
      .each { FileUtils.remove_entry(it) }
  end

  def get(path, **) = request.get(path, "HTTP_HOST" => "nas:8765", **)

  it "lists the shows with their feed URLs" do
    expect(get("/").body)
      .to include("http://nas:8765/shows/My%20Talks/feed.xml")
  end

  it "serves a show's feed with its converted episodes", :aggregate_failures do
    response = get("/shows/My%20Talks/feed.xml")
    titles = REXML::XPath.match(REXML::Document.new(response.body), "//item/title")

    expect(response.content_type).to start_with("application/rss+xml")
    expect(titles.map(&:text)).to eq(["Converted"])
  end

  it "serves audio with support for partial downloads", :aggregate_failures do
    url = REXML::XPath.first(
      REXML::Document.new(get("/shows/My%20Talks/feed.xml").body),
      "//enclosure"
    ).attributes["url"]

    response = get(URI(url).path, "HTTP_RANGE" => "bytes=2-4")

    expect(response.status).to eq(206)
    expect(response.content_type).to eq("audio/x-m4a")
    expect(response.body).to eq("234")
  end

  it "serves the show's artwork", :aggregate_failures do
    show = library.show("My Talks")
    artwork_cache.store(show.artwork) { File.write(it, "jpeg") }
    url = REXML::XPath.first(
      REXML::Document.new(get("/shows/My%20Talks/feed.xml").body),
      "//channel/itunes:image"
    ).attributes["href"]

    response = get(URI(url).path)

    expect(response.content_type).to eq("image/jpeg")
    expect(response.body).to eq("jpeg")
  end

  it "responds with not found for unknown shows", :aggregate_failures do
    expect(get("/shows/Missing/feed.xml").status).to eq(404)
    expect(get("/other").status).to eq(404)
  end

  it "logs requests" do
    get("/favicon.ico")

    expect(log.string).to include("GET /favicon.ico").and include(" 404 ")
  end
end
