class ServerMonitorsController < ApplicationController
  before_action :set_monitor, only: [:destroy, :show]

  def index
    @active_monitors = Current.user.server_monitors.where(active: true).order(created_at: :desc)
    @inactive_monitors = Current.user.server_monitors.where(active: false).order(created_at: :desc)
  end

  def show
    @render_time_ms = (Time.current.to_f * 1000).to_i
    @ping_results = @monitor.ping_results
                             .where(created_at: 24.hours.ago..)
                             .order(created_at: :asc)
  end

  def create
    url = normalize_url(params.dig(:ping_result, :target_url))
    @monitor = Current.user.server_monitors.find_or_initialize_by(target_url: url)

    was_active = @monitor.persisted? && @monitor.active?

    attrs = { active: true }
    attrs[:interval_seconds] = params.dig(:ping_result, :interval_seconds) if params.dig(:ping_result, :interval_seconds).present?
    @monitor.assign_attributes(attrs)

    if @monitor.save
      MonitorPingJob.perform_later(@monitor) unless was_active
      notice = was_active ? "Updated monitor for #{url}." : "Now monitoring #{url}."
      redirect_to monitors_path, notice: notice
    else
      redirect_to ping_results_path, alert: @monitor.errors.full_messages.to_sentence
    end
  end

  def destroy
    @monitor.stop!
    redirect_to monitors_path, notice: "Stopped monitoring #{@monitor.target_url}."
  end

  private

  def set_monitor
    @monitor = Current.user.server_monitors.find(params.expect(:id))
  end

  def normalize_url(url)
    return url if url.match?(/\Ahttps?:\/\//i)
    "https://#{url}"
  end
end
