require "json"

class Earshot::Probe
  def initialize(command: "ffprobe", runner: Earshot::CommandRunner.new)
    @command = command
    @runner = runner
  end

  def call(path)
    output = runner.call(
      command, "-v", "error", "-print_format", "json",
      "-show_format", "-show_streams", path
    )
    Earshot::FfprobeOutput.new(JSON.parse(output)).to_metadata
  end

  private

  attr_reader :command
  attr_reader :runner
end
