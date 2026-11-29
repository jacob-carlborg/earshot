require_relative "config/boot"
require "fileutils"
require "logger"

videos_directory = ENV.fetch("VIDEOS_DIR", "/videos")
cache_directory = ENV.fetch("CACHE_DIR", "/cache")
scan_interval = Integer(ENV.fetch("SCAN_INTERVAL", "60"))

FileUtils.mkdir_p(cache_directory)
$stdout.sync = true
logger = Logger.new($stdout)

library = Earshot::Library.new(root: videos_directory)
cache = Earshot::AudioCache.new(directory: cache_directory)
converter = Earshot::Converter.new(library:, cache:, logger:)
Earshot::Scheduler.new(task: converter, interval: scan_interval, logger:).start

run Earshot::App.build(
  catalog: Earshot::Catalog.new(library:, cache:),
  audio_directory: cache_directory,
  logger:
)
