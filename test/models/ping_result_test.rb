require "test_helper"

class PingResultTest < ActiveSupport::TestCase
  test "valid with all required attributes" do
    ping = PingResult.new(
      target_url: "https://example.com",
      status: true,
      response_time_ms: 123.4,
      http_status_code: 200
    )
    assert ping.valid?
  end

  test "invalid without target_url" do
    ping = PingResult.new(status: true, response_time_ms: 100.0, http_status_code: 200)
    assert_not ping.valid?
    assert_includes ping.errors[:target_url], "can't be blank"
  end

  test "status defaults to false" do
    ping = PingResult.new(target_url: "https://example.com")
    assert_equal false, ping.status
  end

  test "fixtures load correctly" do
    assert ping_results(:up).status
    assert_not ping_results(:down).status
  end

  test "belongs to monitor optionally" do
    ping = PingResult.new(target_url: "https://example.com")
    assert ping.valid?
    assert_nil ping.server_monitor
  end

  test "up fixture is associated with active_monitor" do
    assert_equal server_monitors(:active_monitor), ping_results(:up).server_monitor
  end
end
