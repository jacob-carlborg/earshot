RSpec.describe Earshot::Feed do
  let(:show) do
    Earshot::Show.new(directory: "Tom & Jerry", videos: [], artwork: cover)
  end
  let(:cover) { build_picture(path: "/videos/Tom & Jerry/cover.jpg") }
  let(:artwork_cache) { instance_double(Earshot::ArtworkCache) }
  let(:episode) do
    Earshot::Episode.new(
      video: build_video(relative_path: "Tom & Jerry/one.mkv"),
      metadata: build_metadata(
        title: "One <1>", published_at: Time.utc(2026, 11, 5, 14, 35, 31),
        duration: 3941.8
      ),
      audio_filename: "abc.m4a",
      audio_size: 1234
    )
  end

  let(:document) do
    xml = described_class.new(
      show:, episodes: [episode], base_url: "http://nas:8765", artwork_cache:
    ).render
    REXML::Document.new(xml)
  end

  before do
    allow(artwork_cache).to receive(:filename).with(cover).and_return("c.jpg")
    allow(artwork_cache).to receive(:filename).with(episode.artwork)
      .and_return("e.jpg")
  end

  def text(xpath) = REXML::XPath.first(document, xpath).text
  def image(xpath) = REXML::XPath.first(document, "#{xpath}/@href")&.value

  it "names the channel after the show" do
    expect(text("//channel/title")).to eq("Tom & Jerry")
  end

  it "describes each episode", :aggregate_failures do
    expect(text("//item/title")).to eq("One <1>")
    expect(text("//item/guid")).to eq("Tom & Jerry/one.mkv")
    expect(text("//item/pubDate")).to eq("Thu, 05 Nov 2026 14:35:31 -0000")
    expect(text("//item/itunes:duration")).to eq("3942")
  end

  it "links the extracted audio" do
    enclosure = REXML::XPath.first(document, "//item/enclosure").attributes

    expect(%w[url length type].to_h { [it, enclosure[it]] }).to eq(
      "url" => "http://nas:8765/audio/abc.m4a",
      "length" => "1234",
      "type" => "audio/x-m4a"
    )
  end

  it "links the show's and the episode's artwork", :aggregate_failures do
    expect(image("//channel/itunes:image"))
      .to eq("http://nas:8765/artwork/c.jpg")
    expect(image("//item/itunes:image"))
      .to eq("http://nas:8765/artwork/e.jpg")
  end

  it "leaves out artwork that isn't rendered yet", :aggregate_failures do
    allow(artwork_cache).to receive(:filename).and_return(nil)

    expect(image("//channel/itunes:image")).to be_nil
    expect(image("//item/itunes:image")).to be_nil
  end
end
