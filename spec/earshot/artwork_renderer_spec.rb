RSpec.describe Earshot::ArtworkRenderer do
  subject(:renderer) { described_class.new(runner:) }

  let(:runner) { instance_double(Earshot::CommandRunner, call: "") }

  it "renders a square JPEG from the artwork's input" do
    renderer.call(artwork: build_picture(path: "in.png"), destination: "out.jpg")

    expect(runner).to have_received(:call).with(
      "ffmpeg", "-nostdin", "-v", "error", "-y", "-i", "in.png",
      "-vf", include("crop=w='min(iw,ih)':h='min(iw,ih)'", "scale=1400:1400"),
      "-frames:v", "1", "-update", "1", "-q:v", "3", "out.jpg"
    )
  end
end
