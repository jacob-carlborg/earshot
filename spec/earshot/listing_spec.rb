RSpec.describe Earshot::Listing do
  subject(:listing) { described_class.new(files:, default_cover:) }

  let(:default_cover) { build_picture(path: "/app/cover.jpg") }
  let(:files) { paths.map { build_file(relative_path: it) } }

  def file(relative_path) = files.find { it.relative_path == relative_path }
  def picture(relative_path) = Earshot::Picture.from(file(relative_path))
  def artwork(title) = listing.shows.find { it.title == title }.artwork

  describe "#shows" do
    let(:paths) { %w[loose.mkv talks/one.mkv talks/two.MP4 talks/notes.txt] }

    it "makes one show per folder, with loose videos in Unsorted" do
      shows = listing.shows.to_h { [it.title, it.videos.map(&:relative_path)] }

      expect(shows).to eq(
        "Unsorted" => ["loose.mkv"],
        "talks" => ["talks/one.mkv", "talks/two.MP4"]
      )
    end
  end

  describe "show artwork" do
    let(:paths) do
      %w[loose.mkv cover.jpg talks/one.mkv talks/Cover.PNG other/one.mkv]
    end

    it "uses the cover picture in the show's folder, ignoring case" do
      expect(artwork("talks")).to eq(picture("talks/Cover.PNG"))
    end

    it "uses the cover picture in the top folder for Unsorted" do
      expect(artwork("Unsorted")).to eq(picture("cover.jpg"))
    end

    it "falls back to the default cover" do
      expect(artwork("other")).to eq(default_cover)
    end
  end

  describe "#videos" do
    let(:paths) { %w[talks/one.mkv talks/one.jpeg talks/two.mkv] }

    it "attaches the picture with the same name as a video" do
      pictures = listing.videos.to_h { [it.relative_path, it.picture] }

      expect(pictures).to eq(
        "talks/one.mkv" => picture("talks/one.jpeg"),
        "talks/two.mkv" => nil
      )
    end
  end
end
