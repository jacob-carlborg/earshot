RSpec.describe Earshot::Picture do
  subject { build_picture }

  it_behaves_like "artwork role"

  it "is identified by the library file it comes from" do
    file = build_file(relative_path: "talks/cover.jpg")

    expect(described_class.from(file))
      .to have_attributes(path: file.path, key: file.key)
  end

  describe ".bundled" do
    let(:root) { Dir.mktmpdir }
    let!(:path) { create_file(root, "cover.jpg", content: "logo") }
    let!(:key) { described_class.bundled(path).key }

    after { FileUtils.remove_entry(root) }

    it "is identified by its content, not its modification time" do
      File.utime(Time.at(0), Time.at(0), path)

      expect(described_class.bundled(path).key).to eq(key)
    end

    it "changes when its content changes" do
      File.write(path, "new logo")

      expect(described_class.bundled(path).key).not_to eq(key)
    end
  end

  it "reads the whole picture" do
    expect(build_picture(path: "/videos/s/cover.jpg").input_arguments)
      .to eq(%w[-i /videos/s/cover.jpg])
  end
end
