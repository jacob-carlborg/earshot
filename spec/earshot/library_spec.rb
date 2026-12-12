RSpec.describe Earshot::Library do
  subject(:library) { described_class.new(root:, default_cover:) }

  let(:root) { Dir.mktmpdir }
  let(:default_cover) { build_picture(path: "/app/cover.jpg") }

  after { FileUtils.remove_entry(root) }

  describe "#shows" do
    it "lists the shows of the videos on disk" do
      create_file(root, "talks/one.mkv")
      create_file(root, "talks/cover.jpg")

      expect(library.shows.first).to have_attributes(
        title: "talks",
        artwork: have_attributes(path: File.join(root, "talks/cover.jpg"))
      )
    end

    it "ignores hidden and QNAP system files" do
      create_file(root, "talks/._one.mkv")
      create_file(root, ".@__thumb/one.mkv")
      create_file(root, "@Recycle/one.mkv")

      expect(library.shows).to be_empty
    end

    it "skips files that disappear while scanning" do
      File.symlink(File.join(root, "missing.mkv"), File.join(root, "gone.mkv"))

      expect(library.shows).to be_empty
    end

    it "uses the bundled cover by default" do
      create_file(root, "talks/one.mkv")

      expect(described_class.new(root:).shows.first.artwork.path)
        .to eq(Earshot::Library::DEFAULT_COVER)
    end
  end

  describe "#show" do
    it "finds a show by its directory" do
      create_file(root, "talks/one.mkv")

      expect(library.show("talks")).to have_attributes(title: "talks")
    end

    it "returns nil for unknown directories" do
      expect(library.show("missing")).to be_nil
    end
  end

  it "reads size and modification time of each video" do
    modified_at = Time.at(1_700_000_000)
    create_file(root, "talks/one.mkv", content: "12345", modified_at:)

    expect(library.videos.first.file).to have_attributes(
      path: File.join(root, "talks/one.mkv"),
      relative_path: "talks/one.mkv",
      size: 5,
      modified_at:
    )
  end
end
