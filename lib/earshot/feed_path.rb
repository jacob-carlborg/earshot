require "erb"
require "rack/utils"

class Earshot::FeedPath
  MOUNT = "/shows"
  FILENAME = "feed.xml"

  def self.for(show)
    segments = show.path_segments.map { ERB::Util.url_encode(it) }
    [MOUNT, *segments, FILENAME].join("/")
  end

  def self.directory(path_within_mount)
    *segments, filename = path_within_mount.split("/").reject(&:empty?)
    return unless filename == FILENAME

    Earshot::Show.directory_for(segments.map { Rack::Utils.unescape_path(it) })
  end
end
