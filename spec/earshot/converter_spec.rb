require "logger"

RSpec.describe Earshot::Converter do
  subject(:converter) do
    described_class.new(library:, cache:, logger:, transcoder:)
  end

  let(:library) { instance_double(Earshot::Library, videos:) }
  let(:cache) { instance_double(Earshot::AudioCache, prune: nil) }
  let(:logger) { instance_double(Logger, info: nil, error: nil) }
  let(:transcoder) { instance_double(Earshot::AudioTranscoder, call: nil) }
  let(:settled) { build_video(relative_path: "s/old.mkv", modified_at: Time.now - 600) }
  let(:videos) { [settled] }

  before { allow(cache).to receive(:cached?).and_return(false) }

  it "transcodes videos that aren't cached yet" do
    converter.call

    expect(transcoder).to have_received(:call).with(settled, cache)
  end

  it "skips videos that are already cached" do
    allow(cache).to receive(:cached?).with(settled).and_return(true)

    converter.call

    expect(transcoder).not_to have_received(:call)
  end

  context "with a video that is still being copied" do
    let(:videos) { [build_video(modified_at: Time.now - 5)] }

    it "waits for the copy to finish" do
      converter.call

      expect(transcoder).not_to have_received(:call)
    end
  end

  it "prunes the cache to the current videos" do
    converter.call

    expect(cache).to have_received(:prune).with(videos)
  end

  it "logs failures and keeps going", :aggregate_failures do
    allow(transcoder).to receive(:call)
      .and_raise(Earshot::CommandRunner::Failed, "ffmpeg failed: bad file")

    converter.call

    expect(logger).to have_received(:error).with(/s\/old.mkv.*bad file/)
    expect(cache).to have_received(:prune)
  end
end
