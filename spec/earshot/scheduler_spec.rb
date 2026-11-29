require "logger"

RSpec.describe Earshot::Scheduler do
  subject(:scheduler) { described_class.new(task:, interval: 60, logger:) }

  let(:task) { instance_double(Earshot::Converter, call: nil) }
  let(:logger) { instance_double(Logger, error: nil) }

  it "runs the task" do
    scheduler.run_once

    expect(task).to have_received(:call)
  end

  it "logs errors instead of stopping" do
    allow(task).to receive(:call).and_raise(Errno::ENOENT, "/videos")

    scheduler.run_once

    expect(logger).to have_received(:error).with(/ENOENT.*\/videos/)
  end
end
