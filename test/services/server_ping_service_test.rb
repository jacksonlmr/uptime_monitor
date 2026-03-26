require "test_helper"

class ServerPingServiceTest < ActiveSupport::TestCase
  # Fake HTTP client for testing
  FakeHttpSuccess = Struct.new(:code)
  FakeHttpError = Class.new(StandardError)

  def fake_http_class(code: "200")
    response = FakeHttpSuccess.new(code)
    Class.new do
      define_singleton_method(:start) { |*_args, **_kwargs| response }
    end
  end

  def error_http_class(error_class, message = "error")
    Class.new do
      define_singleton_method(:start) { |*_args, **_kwargs| raise error_class, message }
    end
  end

  def user
    users(:one)
  end

  test "creates and returns a persisted PingResult on success" do
    assert_difference "PingResult.count", 1 do
      result = ServerPingService.call("https://example.com", http: fake_http_class, user: user)
      assert_instance_of PingResult, result
      assert result.persisted?
    end
  end

  test "sets status true for 2xx response" do
    result = ServerPingService.call("https://example.com", http: fake_http_class(code: "200"), user: user)
    assert result.status
    assert_equal 200, result.http_status_code
  end

  test "sets status true for 3xx response" do
    result = ServerPingService.call("https://example.com", http: fake_http_class(code: "301"), user: user)
    assert result.status
    assert_equal 301, result.http_status_code
  end

  test "sets status false for 5xx response" do
    result = ServerPingService.call("https://example.com", http: fake_http_class(code: "500"), user: user)
    assert_not result.status
    assert_equal 500, result.http_status_code
  end

  test "sets status false for 4xx response" do
    result = ServerPingService.call("https://example.com", http: fake_http_class(code: "404"), user: user)
    assert_not result.status
    assert_equal 404, result.http_status_code
  end

  test "captures response_time_ms as a non-negative float" do
    result = ServerPingService.call("https://example.com", http: fake_http_class, user: user)
    assert_kind_of Float, result.response_time_ms
    assert result.response_time_ms >= 0
  end

  test "stores the target_url in the record" do
    result = ServerPingService.call("https://example.com", http: fake_http_class, user: user)
    assert_equal "https://example.com", result.target_url
  end

  test "handles connection errors gracefully" do
    assert_difference "PingResult.count", 1 do
      result = ServerPingService.call("https://unreachable.example.com",
                                      http: error_http_class(Errno::ECONNREFUSED), user: user)
      assert_not result.status
      assert_not_nil result.error_message
      assert_equal 0, result.http_status_code
    end
  end

  test "handles timeout errors gracefully" do
    result = ServerPingService.call("https://slow.example.com",
                                    http: error_http_class(Net::ReadTimeout, "execution expired"), user: user)
    assert_not result.status
    assert_match(/timeout/i, result.error_message)
  end

  test "sets status true for response at boundary 399" do
    result = ServerPingService.call("https://example.com", http: fake_http_class(code: "399"), user: user)
    assert result.status
    assert_equal 399, result.http_status_code
  end

  test "sets status false for response at boundary 400" do
    result = ServerPingService.call("https://example.com", http: fake_http_class(code: "400"), user: user)
    assert_not result.status
    assert_equal 400, result.http_status_code
  end

  test "handles invalid URI gracefully" do
    assert_difference "PingResult.count", 1 do
      result = ServerPingService.call("not a valid url", user: user)
      assert_not result.status
      assert_not_nil result.error_message
      assert_equal 0, result.http_status_code
    end
  end

  test "handles SocketError gracefully" do
    result = ServerPingService.call("https://example.com",
                                    http: error_http_class(SocketError, "getaddrinfo: Name or service not known"), user: user)
    assert_not result.status
    assert_not_nil result.error_message
  end

  test "handles open timeout errors gracefully" do
    result = ServerPingService.call("https://example.com",
                                    http: error_http_class(Net::OpenTimeout, "execution expired"), user: user)
    assert_not result.status
    assert_match(/timeout/i, result.error_message)
  end

  test "prepends https:// to a bare hostname" do
    result = ServerPingService.call("github.com", http: fake_http_class, user: user)
    assert_equal "https://github.com", result.target_url
  end

  test "does not modify a url that already has https://" do
    result = ServerPingService.call("https://github.com", http: fake_http_class, user: user)
    assert_equal "https://github.com", result.target_url
  end

  test "does not modify a url that already has http://" do
    result = ServerPingService.call("http://github.com", http: fake_http_class, user: user)
    assert_equal "http://github.com", result.target_url
  end

  test "saves monitor_id when monitor kwarg is provided" do
    monitor = server_monitors(:active_monitor)
    result = ServerPingService.call("https://example.com", http: fake_http_class, user: user, monitor: monitor)
    assert_equal monitor.id, result.reload.server_monitor_id
  end

  test "monitor_id is nil when monitor kwarg is omitted" do
    result = ServerPingService.call("https://example.com", http: fake_http_class, user: user)
    assert_nil result.server_monitor_id
  end
end
