RSpec.describe Earshot::Video do
  it "is identified by its file" do
    file = build_file(relative_path: "show/My Episode.mkv")
    video = described_class.new(file:, picture: nil)

    expect(video).to have_attributes(
      key: file.key, path: file.path, relative_path: "show/My Episode.mkv",
      directory: "show", default_title: "My Episode"
    )
  end

  describe "#settled?" do
    let(:now) { Time.at(10_000) }

    it "is settled when untouched for the quiet period" do
      video = build_video(modified_at: now - 120)

      expect(video).to be_settled(now:, quiet_period: 120)
    end

    it "is not settled while recently modified" do
      video = build_video(modified_at: now - 30)

      expect(video).not_to be_settled(now:, quiet_period: 120)
    end
  end
end
