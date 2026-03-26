class MonitorPingJob < ApplicationJob
  queue_as :default
  discard_on ActiveRecord::RecordNotFound

  def perform(monitor)
    monitor.reload
    return unless monitor.active?

    ServerPingService.call(monitor.target_url, user: monitor.user, monitor: monitor)

    monitor.reload
    self.class.set(wait: monitor.interval_seconds.seconds).perform_later(monitor) if monitor.active?
  end
end
