# frozen_string_literal: true

gem('minitest')
gem('starkcore', '~> 0.8')
require('minitest/autorun')
require('./lib/starkinfra')

FakeReply = Struct.new(:code, :body) unless defined?(FakeReply)

# Offline on purpose: only the outgoing HTTP call (Net::HTTP.start) is replaced, so the request is built and signed for real.
# The request to the sandbox is in test_pixbalance.rb.
describe(StarkInfra::ApiClient, '#api-client# (offline)') do
  def build_api_client(**extra)
    private_key, = StarkInfra::Key.create
    StarkInfra::ApiClient.new(environment: 'sandbox', id: '5656565656565656', private_key: private_key, **extra)
  end

  def with_fake_api(reply_body)
    sent = []
    http = Object.new
    http.define_singleton_method(:request) { |req| sent << req; FakeReply.new('200', reply_body) }
    original_start = Net::HTTP.method(:start)
    Net::HTTP.define_singleton_method(:start) { |*_args, **_kwargs, &block| block.call(http) }
    begin
      yield(sent)
    ensure
      Net::HTTP.define_singleton_method(:start, original_start)
    end
  end

  it 'has the access id without workspace' do
    expect(build_api_client.access_id).must_equal('api-client/5656565656565656')
  end

  it 'has the access id with workspace' do
    api_client = build_api_client(workspace_id: '4848484848484848')

    expect(api_client.access_id).must_equal('api-client/5656565656565656/workspace/4848484848484848')
  end

  it 'replaces the workspace in a copy' do
    api_client = build_api_client(workspace_id: '4848484848484848')
    replaced = StarkInfra::ApiClient.replace(api_client, '1212121212121212')

    expect(replaced).must_be_instance_of(StarkInfra::ApiClient)
    expect(replaced.access_id).must_equal('api-client/5656565656565656/workspace/1212121212121212')
    expect(replaced.id).must_equal(api_client.id)
    expect(replaced.environment).must_equal(api_client.environment)
    expect(replaced.pem).must_equal(api_client.pem)
    expect(api_client.workspace_id).must_equal('4848484848484848')
    expect(api_client.access_id).must_equal('api-client/5656565656565656/workspace/4848484848484848')
  end

  it 'signs the request when passed as user' do
    api_client = build_api_client(workspace_id: '4848484848484848')
    with_fake_api('{"balances": [{"id": "1"}]}') do |sent|
      balance = StarkInfra::PixBalance.get(user: api_client)

      expect(balance.id).must_equal('1')
      expect(sent[0]['Access-Id']).must_equal('api-client/5656565656565656/workspace/4848484848484848')
    end
  end

  it 'signs the request when set as default user' do
    original_user = StarkInfra.user
    StarkInfra.user = build_api_client
    begin
      with_fake_api('{"balances": [{"id": "1"}]}') do |sent|
        StarkInfra::PixBalance.get

        expect(sent[0]['Access-Id']).must_equal('api-client/5656565656565656')
      end
    ensure
      StarkInfra.user = original_user
    end
  end
end
