Earshot::Video = Data.define(:file, :picture) do
  def path = file.path
  def relative_path = file.relative_path
  def modified_at = file.modified_at
  def key = file.key
  def directory = file.directory
  def default_title = file.name

  def settled?(now:, quiet_period:) = modified_at <= now - quiet_period
end
