Earshot::Metadata = Data.define(
  :title, :published_at, :duration, :description, :audio_codec
) do
  def audio_copyable? = audio_codec == "aac"
end
