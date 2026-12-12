RSpec.describe Earshot::ArtworkCache do
  subject(:cache) { described_class.new(directory:) }

  let(:directory) { Dir.mktmpdir }
  let(:artwork) { build_picture }

  after { FileUtils.remove_entry(directory) }

  def store(artwork) = cache.store(artwork) { File.write(it, "jpeg") }

  it "has nothing before the artwork is stored", :aggregate_failures do
    expect(cache).not_to be_cached(artwork)
    expect(cache.filename(artwork)).to be_nil
  end

  it "names stored artwork after its key", :aggregate_failures do
    store(artwork)

    expect(cache).to be_cached(artwork)
    expect(cache.filename(artwork)).to eq("#{artwork.key}.jpg")
    expect(File.read(File.join(directory, cache.filename(artwork))))
      .to eq("jpeg")
  end

  it "leaves nothing behind when rendering fails", :aggregate_failures do
    expect { cache.store(artwork) { File.write(it, "x") && raise("boom") } }
      .to raise_error("boom")
    expect(cache).not_to be_cached(artwork)
    expect(Dir.children(directory)).to be_empty
  end

  it "prunes artwork that is no longer used", :aggregate_failures do
    kept = build_picture(path: "/videos/kept.jpg")
    removed = build_picture(path: "/videos/removed.jpg")
    store(kept)
    store(removed)

    cache.prune([kept])

    expect(cache).to be_cached(kept)
    expect(cache).not_to be_cached(removed)
  end

  it "leaves directories alone when pruning" do
    FileUtils.mkdir(File.join(directory, "folder"))

    cache.prune([])

    expect(Dir.children(directory)).to eq(["folder"])
  end
end
