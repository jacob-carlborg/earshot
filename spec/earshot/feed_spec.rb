RSpec.describe Earshot::Feed do
  let(:show) { Earshot::Show.new(directory: "Tom & Jerry", videos: []) }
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
      show:, episodes: [episode], base_url: "http://nas:8765"
    ).render
    REXML::Document.new(xml)
  end

  def text(xpath) = REXML::XPath.first(document, xpath).text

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
end
