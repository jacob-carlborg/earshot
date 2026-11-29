RSpec.describe Earshot::AudioExtractor do
  subject(:extractor) { described_class.new(runner:) }

  let(:runner) { instance_double(Earshot::CommandRunner, call: "") }

  def extract(audio_codec)
    extractor.call(
      source: "in.mkv", destination: "out.m4a",
      metadata: build_metadata(audio_codec:)
    )
  end

  def command(*codec_arguments)
    %w[ffmpeg -nostdin -v error -y -i in.mkv -map 0:a:0 -vn -sn -dn] +
      codec_arguments + %w[-movflags +faststart out.m4a]
  end

  it "copies AAC audio without re-encoding" do
    extract("aac")

    expect(runner).to have_received(:call)
      .with(*command("-c:a", "copy"))
  end

  it "encodes other audio to AAC" do
    extract("opus")

    expect(runner).to have_received(:call)
      .with(*command("-c:a", "aac", "-b:a", "128k"))
  end
end
