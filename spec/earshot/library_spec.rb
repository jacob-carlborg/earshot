RSpec.describe Earshot::Library do
  subject(:library) { described_class.new(root:) }

  let(:root) { Dir.mktmpdir }

  after { FileUtils.remove_entry(root) }

  describe "#shows" do
    it "makes one show per folder, with loose files in Unsorted" do
      create_file(root, "loose.mkv")
      create_file(root, "talks/one.mkv")
      create_file(root, "talks/two.MP4")

      shows = library.shows.to_h { [it.title, it.videos.map(&:relative_path)] }

      expect(shows).to eq(
        "Unsorted" => ["loose.mkv"],
        "talks" => ["talks/one.mkv", "talks/two.MP4"].sort
      )
    end

    it "ignores non-video, hidden and QNAP system files" do
      create_file(root, "talks/notes.txt")
      create_file(root, "talks/._one.mkv")
      create_file(root, ".@__thumb/one.mkv")
      create_file(root, "@Recycle/one.mkv")

      expect(library.shows).to be_empty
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

    expect(library.videos.first).to have_attributes(
      path: File.join(root, "talks/one.mkv"),
      relative_path: "talks/one.mkv",
      size: 5,
      modified_at:
    )
  end
end
