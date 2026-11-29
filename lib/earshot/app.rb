require "rack"

class Earshot::App
  AUDIO_HEADERS = { "content-type" => "audio/x-m4a" }.freeze

  def self.build(catalog:, audio_directory:, logger:)
    Rack::Builder.new do
      use Rack::CommonLogger, logger
      map("/audio") { run Rack::Files.new(audio_directory, AUDIO_HEADERS) }
      map(Earshot::FeedPath::MOUNT) do
        run Earshot::FeedEndpoint.new(catalog:)
      end
      map("/") { run Earshot::IndexEndpoint.new(catalog:) }
    end
  end
end
