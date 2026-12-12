require "logger"

RSpec.describe Earshot::Scheduler do
  subject(:scheduler) { described_class.new(tasks:, interval: 60, logger:) }

  let(:tasks) { [first, second] }
  let(:first) { instance_double(Earshot::Converter, call: nil) }
  let(:second) { instance_double(Earshot::ArtworkConverter, call: nil) }
  let(:logger) { instance_double(Logger, error: nil) }

  it "runs the tasks", :aggregate_failures do
    scheduler.run_once

    expect(first).to have_received(:call)
    expect(second).to have_received(:call)
  end

  it "logs errors and runs the remaining tasks", :aggregate_failures do
    allow(first).to receive(:call).and_raise(Errno::ENOENT, "/videos")

    scheduler.run_once

    expect(logger).to have_received(:error).with(/ENOENT.*\/videos/)
    expect(second).to have_received(:call)
  end
end
