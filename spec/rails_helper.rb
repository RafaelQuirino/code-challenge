require "spec_helper"
ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rspec/rails"

RSpec.configure do |config|
  config.fixture_paths = [Rails.root.join("test/fixtures")]
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
end
