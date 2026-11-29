class Earshot::AudioExtractor
  def initialize(
    command: "ffmpeg", runner: Earshot::CommandRunner.new, bitrate: "128k"
  )
    @command = command
    @runner = runner
    @bitrate = bitrate
  end

  def call(source:, destination:, metadata:)
    runner.call(
      command, "-nostdin", "-v", "error", "-y", "-i", source,
      "-map", "0:a:0", "-vn", "-sn", "-dn", *codec_arguments(metadata),
      "-movflags", "+faststart", destination
    )
  end

  private

  attr_reader :command
  attr_reader :runner
  attr_reader :bitrate

  def codec_arguments(metadata)
    metadata.audio_copyable? ? %w[-c:a copy] : ["-c:a", "aac", "-b:a", bitrate]
  end
end
