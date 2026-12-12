RSpec.describe Earshot::VideoFrame do
  subject(:frame) { described_class.new(video:, duration: 125.0) }

  let(:video) { build_video(relative_path: "s/talk.mkv") }

  it_behaves_like "artwork role"

  it "is identified by its video" do
    expect(frame).to have_attributes(key: video.key, path: "/videos/s/talk.mkv")
  end

  it "reads the video from a tenth of the way in" do
    expect(frame.input_arguments).to eq(%w[-ss 12.500 -i /videos/s/talk.mkv])
  end
end
