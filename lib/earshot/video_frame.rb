Earshot::VideoFrame = Data.define(:video, :duration) do
  def key = video.key
  def path = video.path
  def input_arguments = ["-ss", format("%.3f", position), "-i", path]

  private

  def position = duration / 10
end
