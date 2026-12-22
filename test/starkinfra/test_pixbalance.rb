# frozen_string_literal: false

require_relative('../test_helper.rb')

describe(StarkInfra::PixBalance, '#pix-balance#') do
  it 'get success' do
    balance = StarkInfra::PixBalance.get
    expect(balance.id).wont_be_nil
    expect(balance.amount).wont_be_nil
    expect(balance.currency).wont_be_nil
    expect(balance.updated).wont_be_nil
  end

  it 'get success with api client' do
    if ENV['SANDBOX_API_CLIENT_ID'].to_s.empty? || ENV['SANDBOX_API_CLIENT_PRIVATE_KEY'].to_s.empty?
      skip('SANDBOX_API_CLIENT_ID and SANDBOX_API_CLIENT_PRIVATE_KEY are not set')
    end

    balance = StarkInfra::PixBalance.get(user: ExampleApiClient.api_client)
    expect(balance.id).wont_be_nil
    expect(balance.amount).wont_be_nil
    expect(balance.currency).wont_be_nil
    expect(balance.updated).wont_be_nil
  end
end
