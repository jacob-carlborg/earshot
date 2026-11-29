class Earshot::Converter
  QUIET_PERIOD = 120

  def initialize(
    library:, cache:, logger:, transcoder: Earshot::AudioTranscoder.new
  )
    @library = library
    @cache = cache
    @logger = logger
    @transcoder = transcoder
  end

  def call
    videos = library.videos
    videos.select { pending?(it) }.each { convert(it) }
    cache.prune(videos)
  end

  private

  attr_reader :library
  attr_reader :cache
  attr_reader :logger
  attr_reader :transcoder

  def pending?(video)
    !cache.cached?(video) &&
      video.settled?(now: Time.now, quiet_period: QUIET_PERIOD)
  end

  def convert(video)
    logger.info("Extracting audio: #{video.relative_path}")
    transcoder.call(video, cache)
  rescue Earshot::CommandRunner::Failed => e
    logger.error("Skipping #{video.relative_path}: #{e.message}")
  end
end
