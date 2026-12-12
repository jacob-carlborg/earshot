class Earshot::Scheduler
  def initialize(tasks:, interval:, logger:)
    @tasks = tasks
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

  def run_once = tasks.each { run(it) }

  private

  attr_reader :tasks
  attr_reader :interval
  attr_reader :logger

  def run(task)
    task.call
  rescue => e
    logger.error("#{e.class}: #{e.message}")
  end
end
