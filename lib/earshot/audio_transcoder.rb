class Earshot::AudioTranscoder
  def initialize(
    probe: Earshot::Probe.new, extractor: Earshot::AudioExtractor.new
  )
    @probe = probe
    @extractor = extractor
  end

  def call(video, cache)
    metadata = probe.call(video.path)
    cache.store(video, metadata) do |destination|
      extractor.call(source: video.path, destination:, metadata:)
    end
  end

  private

  attr_reader :probe
  attr_reader :extractor
end
