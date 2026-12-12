RSpec.describe Earshot::AudioCache do
  subject(:cache) { described_class.new(directory:) }

  let(:directory) { Dir.mktmpdir }
  let(:video) { build_video }
  let(:metadata) { build_metadata(title: "T", published_at: Time.at(100)) }

  after { FileUtils.remove_entry(directory) }

  def store(video) = cache.store(video, metadata) { File.write(it, "audio") }

  it "has no episode before the audio is stored", :aggregate_failures do
    expect(cache).not_to be_cached(video)
    expect(cache.episode(video)).to be_nil
  end

  it "returns the stored episode" do
    store(video)

    expect(cache.episode(video)).to have_attributes(
      video:, metadata:, audio_filename: "#{video.key}.m4a", audio_size: 5
    )
  end

  it "leaves nothing behind when writing the audio fails", :aggregate_failures do
    expect { cache.store(video, metadata) { File.write(it, "x") && raise("boom") } }
      .to raise_error("boom")
    expect(cache).not_to be_cached(video)
    expect(Dir.children(directory)).to be_empty
  end

  it "prunes audio of videos that are gone", :aggregate_failures do
    kept = build_video(relative_path: "s/kept.mkv")
    removed = build_video(relative_path: "s/removed.mkv")
    store(kept)
    store(removed)

    cache.prune([kept])

    expect(cache).to be_cached(kept)
    expect(cache).not_to be_cached(removed)
    expect(Dir.children(directory)).to all(start_with(kept.key))
  end

  it "leaves directories alone when pruning" do
    Dir.mkdir(File.join(directory, "artwork"))

    cache.prune([])

    expect(Dir.children(directory)).to eq(["artwork"])
  end
end
