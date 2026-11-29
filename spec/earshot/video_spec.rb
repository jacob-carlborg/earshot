RSpec.describe Earshot::Video do
  describe "#key" do
    it "is stable for the same file" do
      expect(build_video.key).to eq(build_video.key)
    end

    it "changes when the file is replaced", :aggregate_failures do
      video = build_video(size: 100, modified_at: Time.at(1000))

      expect(build_video(size: 200, modified_at: Time.at(1000)).key)
        .not_to eq(video.key)
      expect(build_video(size: 100, modified_at: Time.at(2000)).key)
        .not_to eq(video.key)
    end
  end

  it "uses the file name without extension as default title" do
    video = build_video(relative_path: "show/My Episode.mkv")

    expect(video.default_title).to eq("My Episode")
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
