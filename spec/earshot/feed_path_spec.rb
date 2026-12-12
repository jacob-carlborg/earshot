RSpec.describe Earshot::FeedPath do
  def show(directory) = Earshot::Show.new(directory:, videos: [], artwork: nil)

  it "builds the root show's path" do
    expect(described_class.for(show("."))).to eq("/shows/feed.xml")
  end

  it "escapes folder names" do
    expect(described_class.for(show("Ruby talks/2026")))
      .to eq("/shows/Ruby%20talks/2026/feed.xml")
  end

  it "maps a path back to the show's directory", :aggregate_failures do
    expect(described_class.directory("/feed.xml")).to eq(".")
    expect(described_class.directory("/Ruby%20talks/2026/feed.xml"))
      .to eq("Ruby talks/2026")
  end

  it "rejects paths that aren't feeds" do
    expect(described_class.directory("/talks/other.xml")).to be_nil
  end
end
