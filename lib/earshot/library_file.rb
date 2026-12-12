require "digest"

Earshot::LibraryFile = Data.define(:path, :relative_path, :size, :modified_at) do
  def key
    identity = [relative_path, size, modified_at.to_i].join("\0")
    Digest::SHA256.hexdigest(identity)[0, 24]
  end

  def directory = File.dirname(relative_path)
  def name = File.basename(relative_path, ".*")
  def stem = relative_path.delete_suffix(File.extname(relative_path))
  def extension = File.extname(relative_path).downcase
end
