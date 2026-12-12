require "rack"

class Earshot::App
  AUDIO_HEADERS = {"content-type" => "audio/x-m4a"}.freeze

  def self.build(catalog:, artwork_cache:, audio_directory:, logger:)
    Rack::Builder.new do
      use Rack::CommonLogger, logger
      map("/audio") { run Rack::Files.new(audio_directory, AUDIO_HEADERS) }
      map("/artwork") { run Rack::Files.new(artwork_cache.directory) }
      map(Earshot::FeedPath::MOUNT) do
        run Earshot::FeedEndpoint.new(catalog:, artwork_cache:)
      end
      map("/") { run Earshot::IndexEndpoint.new(catalog:) }
    end
  end
end
