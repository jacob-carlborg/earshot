require_relative "../config/boot"
require "rexml/document"
require "rack/mock"
require "logger"
require "stringio"
require "tmpdir"

Dir[File.join(__dir__, "support/**/*.rb")].each { require it }

RSpec.configure do |config|
  config.disable_monkey_patching!
  config.order = :random
  config.include VideoHelpers
end
