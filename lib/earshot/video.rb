require "digest"

Earshot::Video = Data.define(:path, :relative_path, :size, :modified_at) do
  def key
    identity = [relative_path, size, modified_at.to_i].join("\0")
    Digest::SHA256.hexdigest(identity)[0, 24]
  end

  def default_title = File.basename(relative_path, ".*")
  def directory = File.dirname(relative_path)

  def settled?(now:, quiet_period:) = modified_at <= now - quiet_period
end
