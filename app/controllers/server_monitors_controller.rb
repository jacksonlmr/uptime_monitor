class ServerMonitorsController < ApplicationController
  before_action :set_monitor, only: [:destroy, :show]

  def index
    @monitors = Current.user.server_monitors.order(created_at: :desc)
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

    if @monitor.persisted? && @monitor.active?
      redirect_to monitors_path, notice: "Already monitoring #{url}." and return
    end

    @monitor.assign_attributes(active: true)
    if @monitor.save
      MonitorPingJob.perform_later(@monitor)
      redirect_to monitors_path, notice: "Now monitoring #{url}."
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
