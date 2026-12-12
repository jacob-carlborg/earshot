Earshot::Episode = Data.define(
  :video, :metadata, :audio_filename, :audio_size
) do
  def guid = video.relative_path
  def title = metadata.title || video.default_title
  def description = metadata.description || title
  def published_at = metadata.published_at || video.modified_at
  def duration = metadata.duration.to_f.round

  def artwork
    video.picture ||
      Earshot::VideoFrame.new(video:, duration: metadata.duration.to_f)
  end
end
