class Earshot::Scheduler
  def initialize(task:, interval:, logger:)
    @task = task
    @interval = interval
    @logger = logger
  end

  def start
    Thread.new do
      loop do
        run_once
        sleep(interval)
      end
    end
  end

  def run_once
    task.call
  rescue StandardError => e
    logger.error("#{e.class}: #{e.message}")
  end

  private

  attr_reader :task
  attr_reader :interval
  attr_reader :logger
end
