RSpec.describe 'POST /operation' do
  let(:payload) do
    {
      user_id: 1,
      positions: [
        { id: 1, price: 100, quantity: 3 },
        { id: 2, price: 50, quantity: 2 },
        { id: 3, price: 40, quantity: 1 },
        { id: 4, price: 150, quantity: 2 }
      ]
    }
  end

  it 'calculates operation correctly' do
    post '/operation', payload.to_json, { 'CONTENT_TYPE' => 'application/json' }

    expect(last_response.status).to eq(200)

    body = json

    expect(body['status']).to eq(200)
    expect(body['user']['id']).to eq(1)

    expect(body['total']).to eq(734.0)

    expect(body['discount']['summ']).to eq(6.0)
    expect(body['discount']['value']).to eq(0.81)

    expect(body['cashback']['will_add']).to eq(31)
    expect(body['cashback']['allowed_summ']).to eq(434.0)

    expect(body['positions'].size).to eq(4)

    noloyalty = body['positions'].find { |p| p['id'] == 4 }
    expect(noloyalty['discount_summ']).to eq(0.0)
  end
end
