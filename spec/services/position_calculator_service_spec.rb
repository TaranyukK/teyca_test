require './services/position_calculator_service'

RSpec.describe PositionCalculatorService, type: :service do
  let(:template) { double(discount: 0, cashback: 5) }

  it 'calculates simple position' do
    position = { id: 1, price: 100, quantity: 2 }

    result = described_class.new(position, nil, template).call

    expect(result[:total]).to eq(200)
    expect(result[:discount_summ]).to eq(0)
    expect(result[:cashback_summ]).to eq(10)
  end

  it 'handles noloyalty product' do
    product = double(type: 'noloyalty', value: nil)

    position = { id: 1, price: 100, quantity: 1 }

    result = described_class.new(position, product, template).call

    expect(result[:cashback_summ]).to eq(0)
    expect(result[:discount_summ]).to eq(0)
  end
end
