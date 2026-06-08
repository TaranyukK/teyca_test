require 'sinatra'
require 'sequel'
require 'json'

DB = Sequel.sqlite('test.db')

require_relative 'models/user'
require_relative 'models/template'
require_relative 'models/product'
require_relative 'models/operation'

require_relative 'services/loyalty_calculator_service'
require_relative 'services/submit_operation_service'

def parse_json_body
  request.body.rewind
  JSON.parse(request.body.read, symbolize_names: true)
end

post '/operation' do
  content_type :json

  payload = parse_json_body
  user = User[payload[:user_id]]

  halt 400, 'Пользователь не найден!' unless user

  result = LoyaltyCalculatorService.new(user).calculate_operation(payload[:positions])

  operation = DB.transaction do
    Operation.create(
      user_id: user.id,
      cashback: result[:cashback][:will_add],
      cashback_percent: result[:cashback][:value],
      discount: result[:discount][:summ],
      discount_percent: result[:discount][:value],
      write_off: 0,
      check_summ: result[:total],
      done: false,
      allowed_write_off: result[:cashback][:allowed_summ]
    )
  end

  result[:operation_id] = operation.id
  result.to_json
end

post '/submit' do
  content_type :json

  payload = parse_json_body
  operation = Operation[payload[:operation_id]]

  halt 400, 'Операция не найдена!' unless operation

  begin
    result = SubmitOperationService.new(operation, payload[:write_off]).call
    result.to_json
  rescue StandardError => e
    halt 400, e.message
  end
end
