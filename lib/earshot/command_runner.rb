require "open3"

class Earshot::CommandRunner
  class Failed < StandardError; end

  def call(*command)
    output, error, status = Open3.capture3(*command)
    raise Failed, failure_message(command, error) unless status.success?

    output
  end

  private

  def failure_message(command, error)
    "#{command.first} failed: #{error.lines.last(5).join.strip}"
  end
end
