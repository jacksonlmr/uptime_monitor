class ServerMonitorsController < ApplicationController
  before_action :set_monitor, only: [:destroy, :show]

  def index
    @active_monitors = Current.user.server_monitors.active.order(created_at: :desc)
    @inactive_monitors = Current.user.server_monitors.inactive.order(created_at: :desc)
  end

  def show
    render_time_ms = (Time.current.to_f * 1000).to_i
    @ping_results = @monitor.ping_results
                             .where(created_at: 24.hours.ago..)
                             .order(created_at: :asc)
    results = @ping_results.to_a
    @chart_id = "monitor-chart-#{@monitor.id}"
    cutoff = Time.at(render_time_ms / 1000.0) - 4.hours
    @initial_data = results.select { |r| r.created_at >= cutoff }
                           .map { |r| [ r.created_at, r.response_time_ms.round(2) ] }
    @all_data_json = results.map { |r| [ r.created_at.to_i * 1000, r.response_time_ms.round(2) ] }
                            .to_json
    @render_time_ms = render_time_ms
  end

  def create
    url = UrlNormalizer.call(params.dig(:ping_result, :target_url))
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
end
