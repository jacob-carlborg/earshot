RSpec.shared_examples "artwork role" do
  it { is_expected.to respond_to(:key) }
  it { is_expected.to respond_to(:path) }
  it { is_expected.to respond_to(:input_arguments) }
end
