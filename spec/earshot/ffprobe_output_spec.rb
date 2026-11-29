RSpec.describe Earshot::FfprobeOutput do
  def metadata_for(tags: {}, streams: [], duration: "3941.796")
    json = { "format" => { "duration" => duration, "tags" => tags },
             "streams" => streams }
    described_class.new(json).to_metadata
  end

  it "reads title, description, duration and audio codec" do
    metadata = metadata_for(
      tags: { "title" => " Episode ", "DESCRIPTION" => "About it" },
      streams: [{ "codec_type" => "video", "codec_name" => "h264" },
                { "codec_type" => "audio", "codec_name" => "aac" }]
    )

    expect(metadata).to have_attributes(
      title: "Episode", description: "About it", duration: 3941.796,
      audio_codec: "aac"
    )
  end

  it "falls back to the comment for description" do
    expect(metadata_for(tags: { "comment" => "Note" }).description)
      .to eq("Note")
  end

  it "treats blank tags as missing" do
    expect(metadata_for(tags: { "title" => "  " }).title).to be_nil
  end

  {
    "2026:11:05 14:35:31" => Time.new(2026, 11, 5, 14, 35, 31),
    "2026-11-05 14:35:31" => Time.new(2026, 11, 5, 14, 35, 31),
    "20261105" => Time.new(2026, 11, 5),
    "2026-11-05T14:35:31Z" => Time.utc(2026, 11, 5, 14, 35, 31)
  }.each do |date, expected|
    it "parses the date #{date}" do
      expect(metadata_for(tags: { "DATE" => date }).published_at)
        .to eq(expected)
    end
  end

  it "ignores unparsable dates" do
    expect(metadata_for(tags: { "date" => "sometime" }).published_at).to be_nil
  end

  it "has no audio codec without an audio stream" do
    expect(metadata_for.audio_codec).to be_nil
  end
end
