require "digest"

Earshot::Picture = Data.define(:path, :key) do
  def self.from(file) = new(path: file.path, key: file.key)

  def self.bundled(path)
    new(path:, key: Digest::SHA256.file(path).hexdigest[0, 24])
  end

  def input_arguments = ["-i", path]
end
