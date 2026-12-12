RSpec.describe Earshot::LibraryFile do
  describe "#key" do
    it "is stable for the same file" do
      expect(build_file.key).to eq(build_file.key)
    end

    it "changes when the file is replaced", :aggregate_failures do
      file = build_file(size: 100, modified_at: Time.at(1000))

      expect(build_file(size: 200, modified_at: Time.at(1000)).key)
        .not_to eq(file.key)
      expect(build_file(size: 100, modified_at: Time.at(2000)).key)
        .not_to eq(file.key)
    end
  end

  it "splits up its relative path" do
    expect(build_file(relative_path: "talks/My Talk.MKV")).to have_attributes(
      directory: "talks", name: "My Talk", stem: "talks/My Talk",
      extension: ".mkv"
    )
  end
end
