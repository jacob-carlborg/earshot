RSpec.describe Earshot::Episode do
  def episode(video: build_video, **metadata)
    described_class.new(
      video:, metadata: build_metadata(**metadata),
      audio_filename: "abc.m4a", audio_size: 1
    )
  end

  it "prefers metadata from the video file" do
    published_at = Time.at(1_000)

    expect(episode(title: "T", description: "D", published_at:))
      .to have_attributes(title: "T", description: "D", published_at:)
  end

  it "falls back to the file's name and modification time" do
    video = build_video(relative_path: "s/Name.mkv", modified_at: Time.at(5))

    expect(episode(video:)).to have_attributes(
      title: "Name", description: "Name", published_at: Time.at(5)
    )
  end

  it "rounds the duration to whole seconds" do
    expect(episode(duration: 59.6).duration).to eq(60)
  end

  it "identifies the episode by the video's path" do
    video = build_video(relative_path: "s/Name.mkv")

    expect(episode(video:).guid).to eq("s/Name.mkv")
  end
end

RSpec.describe Earshot::Episode, "#artwork" do
  def episode(video) = described_class.new(
    video:, metadata: build_metadata(duration: 60.0),
    audio_filename: "abc.m4a", audio_size: 1
  )

  it "uses the picture next to the video" do
    picture = build_picture(path: "/videos/s/Name.jpg")

    expect(episode(build_video(picture:)).artwork).to eq(picture)
  end

  it "falls back to a frame from the video" do
    video = build_video

    expect(episode(video).artwork)
      .to eq(Earshot::VideoFrame.new(video:, duration: 60.0))
  end
end
