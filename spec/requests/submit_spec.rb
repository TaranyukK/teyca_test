RSpec.describe 'POST /submit' do
  let(:operation_id) do
    payload = {
      user_id: 1,
      positions: [
        { id: 1, price: 100, quantity: 3 }
      ]
    }

    post '/operation', payload.to_json, { 'CONTENT_TYPE' => 'application/json' }
    json['operation_id']
  end

  it 'applies write off correctly' do
    payload = {
      operation_id: operation_id,
      write_off: 150
    }

    post '/submit', payload.to_json, { 'CONTENT_TYPE' => 'application/json' }

    expect(last_response.status).to eq(200)

    body = json

    expect(body['status']).to eq(200)
    expect(body['operation']['write_off']).to eq(150)
    expect(body['operation']['cashback']).to be >= 0
  end

  it 'rejects invalid write off' do
    payload = {
      operation_id: operation_id,
      write_off: 999_999
    }

    post '/submit', payload.to_json, { 'CONTENT_TYPE' => 'application/json' }

    expect(last_response.status).to eq(400)
  end
end
