require "erb"

class Earshot::Template
  DIRECTORY = File.expand_path("../../templates", __dir__)

  def self.load(name)
    ERB.new(File.read(File.join(DIRECTORY, name)), trim_mode: "-")
  end
end
