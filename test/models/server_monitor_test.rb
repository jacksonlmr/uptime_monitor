require "test_helper"

class ServerMonitorTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  def build_monitor(overrides = {})
    ServerMonitor.new(
      { user: users(:one), target_url: "https://new.example.com", active: true, interval_seconds: 300 }.merge(overrides)
    )
  end

  test "valid with required attributes" do
    assert build_monitor.valid?
  end

  test "invalid without target_url" do
    m = build_monitor(target_url: nil)
    assert_not m.valid?
    assert_includes m.errors[:target_url], "can't be blank"
  end

  test "invalid without user" do
    m = build_monitor(user: nil)
    assert_not m.valid?
  end

  test "invalid with duplicate target_url for the same user" do
    server_monitors(:active_monitor) # already exists for user one + https://example.com
    m = build_monitor(target_url: "https://example.com")
    assert_not m.valid?
    assert m.errors[:target_url].any?
  end

  test "valid with same target_url for a different user" do
    other_user = User.create!(email_address: "other2@example.com", password: "password")
    m = ServerMonitor.new(user: other_user, target_url: "https://example.com", interval_seconds: 300)
    assert m.valid?
  ensure
    other_user.destroy
  end

  test "invalid with interval_seconds of 0" do
    assert_not build_monitor(interval_seconds: 0).valid?
  end

  test "invalid with interval_seconds of -1" do
    assert_not build_monitor(interval_seconds: -1).valid?
  end

  test "active scope returns only active monitors" do
    active = ServerMonitor.active
    assert_includes active, server_monitors(:active_monitor)
    assert_not_includes active, server_monitors(:stopped_monitor)
  end

  test "inactive scope returns only inactive monitors" do
    inactive = ServerMonitor.inactive
    assert_includes inactive, server_monitors(:stopped_monitor)
    assert_not_includes inactive, server_monitors(:active_monitor)
  end

  test "stop! sets active to false" do
    m = server_monitors(:active_monitor)
    m.stop!
    assert_not m.reload.active?
  end

  test "start! sets active to true and enqueues MonitorPingJob" do
    m = server_monitors(:stopped_monitor)
    assert_enqueued_with(job: MonitorPingJob) do
      m.start!
    end
    assert m.reload.active?
  end
end
