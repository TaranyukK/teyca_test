require 'rack/test'
require 'rspec'
require 'json'

ENV['RACK_ENV'] = 'test'

require_relative '../app'

RSpec.configure do |config|
  config.include Rack::Test::Methods
end

def app
  Sinatra::Application
end

def json
  JSON.parse(last_response.body)
end
