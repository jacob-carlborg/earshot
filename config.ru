require_relative "config/boot"
require "fileutils"
require "logger"

videos_directory = ENV.fetch("VIDEOS_DIR", "/videos")
cache_directory = ENV.fetch("CACHE_DIR", "/cache")
artwork_directory = File.join(cache_directory, "artwork")
scan_interval = Integer(ENV.fetch("SCAN_INTERVAL", "60"))

FileUtils.mkdir_p(artwork_directory)
$stdout.sync = true
logger = Logger.new($stdout)

library = Earshot::Library.new(root: videos_directory)
cache = Earshot::AudioCache.new(directory: cache_directory)
artwork_cache = Earshot::ArtworkCache.new(directory: artwork_directory)
catalog = Earshot::Catalog.new(library:, cache:)

tasks = [
  Earshot::Converter.new(library:, cache:, logger:),
  Earshot::ArtworkConverter.new(catalog:, cache: artwork_cache, logger:)
]
Earshot::Scheduler.new(tasks:, interval: scan_interval, logger:).start

run Earshot::App.build(
  catalog:, artwork_cache:, audio_directory: cache_directory, logger:
)
