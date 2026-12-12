class Earshot::ArtworkRenderer
  SIZE = 1400
  FILTER = [
    "thumbnail",
    "crop=w='min(iw,ih)':h='min(iw,ih)'",
    "scale=#{SIZE}:#{SIZE}",
    "setsar=1",
    "format=yuvj420p"
  ].join(",").freeze

  def initialize(command: "ffmpeg", runner: Earshot::CommandRunner.new)
    @command = command
    @runner = runner
  end

  def call(artwork:, destination:)
    runner.call(
      command, "-nostdin", "-v", "error", "-y", *artwork.input_arguments,
      "-vf", FILTER, "-frames:v", "1", "-update", "1", "-q:v", "3",
      destination
    )
  end

  private

  attr_reader :command
  attr_reader :runner
end
