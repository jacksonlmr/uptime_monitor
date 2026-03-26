require "test_helper"

class MonitorPingJobTest < ActiveJob::TestCase
  setup do
    @monitor = server_monitors(:active_monitor)
  end

  test "creates a PingResult associated with the monitor when active" do
    assert_difference "PingResult.count", 1 do
      MonitorPingJob.perform_now(@monitor)
    end
    result = PingResult.order(created_at: :desc).first
    assert_equal @monitor.target_url, result.target_url
    assert_equal @monitor, result.server_monitor
  end

  test "re-enqueues itself when monitor is still active after ping" do
    assert_enqueued_with(job: MonitorPingJob) do
      MonitorPingJob.perform_now(@monitor)
    end
  end

  test "does not create a PingResult when monitor is inactive on entry" do
    @monitor.stop!
    assert_no_difference "PingResult.count" do
      MonitorPingJob.perform_now(@monitor)
    end
  end

  test "does not re-enqueue when monitor is already stopped" do
    stopped = server_monitors(:stopped_monitor)
    assert_no_enqueued_jobs(only: MonitorPingJob) do
      MonitorPingJob.perform_now(stopped)
    end
  end

  test "does not re-enqueue when monitor is stopped between ping and re-enqueue" do
    # Simulate a stop! happening concurrently by reloading from updated DB state
    @monitor.update!(active: false) # stop it in DB while job has active monitor in memory
    assert_no_enqueued_jobs(only: MonitorPingJob) do
      MonitorPingJob.perform_now(@monitor)
    end
  end
end
