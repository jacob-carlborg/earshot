require "time"

class Earshot::FfprobeOutput
  DATE_FORMATS = ["%Y:%m:%d %H:%M:%S", "%Y-%m-%d %H:%M:%S", "%Y%m%d"].freeze

  def initialize(json)
    @format = json.fetch("format", {})
    @streams = json.fetch("streams", [])
  end

  def to_metadata
    Earshot::Metadata.new(
      title: tag("title"),
      published_at:,
      duration: format["duration"]&.to_f,
      description: tag("description") || tag("comment"),
      audio_codec: audio_stream&.fetch("codec_name", nil)
    )
  end

  private

  attr_reader :format
  attr_reader :streams

  def tags = @tags ||= format.fetch("tags", {}).transform_keys(&:downcase)
  def tag(name) = tags[name]&.strip&.then { it.empty? ? nil : it }
  def audio_stream = streams.find { it["codec_type"] == "audio" }

  def published_at
    date = tag("date") or return
    DATE_FORMATS.lazy.filter_map { parse_time(date, it) }.first ||
      parse_iso8601(date)
  end

  def parse_time(value, format)
    Time.strptime(value, format)
  rescue ArgumentError
    nil
  end

  def parse_iso8601(value)
    Time.iso8601(value)
  rescue ArgumentError
    nil
  end
end
