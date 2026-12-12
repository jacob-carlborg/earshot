require "logger"

RSpec.describe Earshot::ArtworkConverter do
  subject(:converter) do
    described_class.new(catalog:, cache:, logger:, renderer:)
  end

  let(:catalog) { instance_double(Earshot::Catalog, artworks:) }
  let(:cache) { Earshot::ArtworkCache.new(directory:) }
  let(:directory) { Dir.mktmpdir }
  let(:logger) { instance_double(Logger, info: nil, error: nil) }
  let(:renderer) { instance_double(Earshot::ArtworkRenderer) }
  let(:artwork) { build_picture(path: "/videos/s/cover.jpg") }
  let(:artworks) { [artwork, artwork] }

  before do
    allow(renderer).to receive(:call) { File.write(it[:destination], "jpeg") }
  end

  after { FileUtils.remove_entry(directory) }

  it "renders each missing artwork once into the cache", :aggregate_failures do
    converter.call

    expect(renderer).to have_received(:call).once
      .with(artwork:, destination: end_with(".jpg"))
    expect(cache).to be_cached(artwork)
  end

  it "skips artwork that is already rendered" do
    cache.store(artwork) { File.write(it, "jpeg") }

    converter.call

    expect(renderer).not_to have_received(:call)
  end

  it "prunes artwork that is no longer used" do
    unused = build_picture(path: "/videos/s/old.jpg")
    cache.store(unused) { File.write(it, "jpeg") }

    converter.call

    expect(cache).not_to be_cached(unused)
  end

  it "logs failures and keeps going", :aggregate_failures do
    other = build_picture(path: "/videos/t/cover.jpg")
    allow(catalog).to receive(:artworks).and_return([artwork, other])
    allow(renderer).to receive(:call).with(artwork:, destination: anything)
      .and_raise(Earshot::CommandRunner::Failed, "ffmpeg failed: bad file")

    converter.call

    expect(logger).to have_received(:error).with(/s\/cover.jpg.*bad file/)
    expect(cache).to be_cached(other)
  end

  it "keeps going when ffmpeg writes no picture", :aggregate_failures do
    other = build_picture(path: "/videos/t/cover.jpg")
    allow(catalog).to receive(:artworks).and_return([artwork, other])
    allow(renderer).to receive(:call).with(artwork:, destination: anything)

    converter.call

    expect(logger).to have_received(:error).with(/s\/cover.jpg/)
    expect(cache).to be_cached(other)
  end
end
