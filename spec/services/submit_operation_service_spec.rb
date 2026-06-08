require './services/submit_operation_service'

RSpec.describe SubmitOperationService, type: :ser do
  it 'updates user bonus and operation' do
    user = User.first
    operation = Operation.create(
      user_id: user.id,
      cashback: 100,
      cashback_percent: 5,
      discount: 0,
      discount_percent: 0,
      write_off: 0,
      check_summ: 1000,
      done: false,
      allowed_write_off: 500
    )

    service = described_class.new(operation, 100)
    result = service.call

    expect(result[:operation][:write_off]).to eq(100)
    expect(operation.reload.done).to eq(true)
  end
end
