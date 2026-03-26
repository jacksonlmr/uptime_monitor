require "test_helper"

class ServerMonitorsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    sign_in_as @user
  end

  # --- index ---

  test "unauthenticated user is redirected to login" do
    sign_out
    get monitors_url
    assert_redirected_to new_session_path
  end

  test "index returns success and shows current user's monitors" do
    get monitors_url
    assert_response :success
    assert_match server_monitors(:active_monitor).target_url, response.body
  end

  test "index shows stopped monitor in response" do
    get monitors_url
    assert_match server_monitors(:stopped_monitor).target_url, response.body
  end

  test "index does not show another user's monitors" do
    other_user = User.create!(email_address: "other3@example.com", password: "password")
    other_monitor = ServerMonitor.create!(user: other_user, target_url: "https://private-other.example.com")
    get monitors_url
    assert_no_match "private-other.example.com", response.body
  ensure
    other_monitor.destroy
    other_user.destroy
  end

  # --- create ---

  test "create starts a new monitor and enqueues MonitorPingJob" do
    assert_difference "ServerMonitor.count", 1 do
      assert_enqueued_with(job: MonitorPingJob) do
        post monitors_url, params: { ping_result: { target_url: "https://brand-new.example.com" } }
      end
    end
    assert_redirected_to monitors_url
  end

  test "create with already-active monitor does not create a duplicate" do
    assert_no_difference "ServerMonitor.count" do
      post monitors_url, params: { ping_result: { target_url: server_monitors(:active_monitor).target_url, interval_seconds: 300 } }
    end
    assert_redirected_to monitors_url
  end

  test "create with already-active monitor updates the interval" do
    monitor = server_monitors(:active_monitor)
    post monitors_url, params: { ping_result: { target_url: monitor.target_url, interval_seconds: 60 } }
    assert_equal 60, monitor.reload.interval_seconds
    assert_redirected_to monitors_url
  end

  test "create reactivates a stopped monitor" do
    stopped = server_monitors(:stopped_monitor)
    assert_no_difference "ServerMonitor.count" do
      assert_enqueued_with(job: MonitorPingJob) do
        post monitors_url, params: { ping_result: { target_url: stopped.target_url } }
      end
    end
    assert stopped.reload.active?
    assert_redirected_to monitors_url
  end

  test "create prepends https when no scheme given" do
    post monitors_url, params: { ping_result: { target_url: "brand-new-bare.example.com" } }
    assert ServerMonitor.exists?(target_url: "https://brand-new-bare.example.com", user: @user)
  end

  test "create sets interval_seconds from params" do
    post monitors_url, params: { ping_result: { target_url: "https://interval-test.example.com", interval_seconds: 45 } }
    assert_equal 45, ServerMonitor.find_by(target_url: "https://interval-test.example.com", user: @user).interval_seconds
  end

  # --- show ---

  test "unauthenticated user is redirected from show" do
    sign_out
    get monitor_url(server_monitors(:active_monitor))
    assert_redirected_to new_session_path
  end

  test "show returns success and displays the monitor's ping history" do
    get monitor_url(server_monitors(:active_monitor))
    assert_response :success
    assert_match "history_#{server_monitors(:active_monitor).id}", response.body
    assert_match ping_results(:up).http_status_code.to_s, response.body
  end

  test "show excludes ping results older than 24 hours" do
    monitor = server_monitors(:active_monitor)
    old = PingResult.create!(
      server_monitor: monitor, user: @user,
      target_url: monitor.target_url,
      status: true, response_time_ms: 99.0, http_status_code: 200,
      created_at: 25.hours.ago
    )
    get monitor_url(monitor)
    assert_response :success
    assert_no_match old.created_at.to_i.to_s, response.body
  ensure
    old.destroy
  end

  test "show embeds chart data attributes in the response" do
    get monitor_url(server_monitors(:active_monitor))
    assert_response :success
    assert_match "data-response-time-chart-all-results-value", response.body
    assert_match "data-response-time-chart-end-time-value", response.body
  end

  test "show does not expose another user's monitor" do
    other_user = User.create!(email_address: "other5@example.com", password: "password")
    other_monitor = ServerMonitor.create!(user: other_user, target_url: "https://other-show.example.com")
    get monitor_url(other_monitor)
    assert_response :not_found
  ensure
    other_monitor.destroy
    other_user.destroy
  end

  # --- destroy ---

  test "destroy stops the monitor and redirects" do
    monitor = server_monitors(:active_monitor)
    delete monitor_url(monitor)
    assert_not monitor.reload.active?
    assert_redirected_to monitors_url
  end

  test "cannot stop another user's monitor" do
    other_user = User.create!(email_address: "other4@example.com", password: "password")
    other_monitor = ServerMonitor.create!(user: other_user, target_url: "https://other-stop.example.com")
    delete monitor_url(other_monitor)
    assert_response :not_found
  ensure
    other_monitor.destroy
    other_user.destroy
  end
end
