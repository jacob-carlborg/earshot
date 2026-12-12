Earshot::Show = Data.define(:directory, :videos, :artwork) do
  def self.root_directory = "."

  def self.directory_for(segments)
    segments.empty? ? root_directory : segments.join("/")
  end

  def title = root? ? "Unsorted" : directory
  def path_segments = root? ? [] : directory.split("/")

  private

  def root? = directory == self.class.root_directory
end
