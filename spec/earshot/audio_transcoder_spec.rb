RSpec.describe Earshot::AudioTranscoder do
  subject(:transcoder) { described_class.new(probe:, extractor:) }

  let(:probe) { instance_double(Earshot::Probe, call: metadata) }
  let(:extractor) { instance_double(Earshot::AudioExtractor, call: "") }
  let(:metadata) { build_metadata(title: "T") }
  let(:directory) { Dir.mktmpdir }
  let(:cache) { Earshot::AudioCache.new(directory:) }
  let(:video) { build_video }

  after { FileUtils.remove_entry(directory) }

  before do
    allow(extractor).to receive(:call) { File.write(it[:destination], "audio") }
  end

  it "extracts the audio into the cache" do
    transcoder.call(video, cache)

    expect(extractor).to have_received(:call).with(
      source: video.path, destination: end_with(".m4a"), metadata:
    )
  end

  it "stores the probed metadata with the audio" do
    transcoder.call(video, cache)

    expect(cache.episode(video)).to have_attributes(metadata:, audio_size: 5)
  end
end
