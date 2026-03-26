class PingResultsController < ApplicationController
  before_action :set_ping_result, only: %i[ show edit update destroy ]

  # GET /ping_results or /ping_results.json
  def index
    @ping_results = Current.user.ping_results.order(created_at: :desc)
  end

  # GET /ping_results/1 or /ping_results/1.json
  def show
  end

  # GET /ping_results/new
  def new
    @ping_result = Current.user.ping_results.new
  end

  # GET /ping_results/1/edit
  def edit
  end

  # POST /ping_results or /ping_results.json
  def create
    ServerPingService.call(params.expect(ping_result: :target_url)[:target_url], user: Current.user)
    redirect_to ping_results_url, notice: "Ping complete."
  end

  # PATCH/PUT /ping_results/1 or /ping_results/1.json
  def update
    respond_to do |format|
      if @ping_result.update(ping_result_params)
        format.html { redirect_to @ping_result, notice: "Ping result was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @ping_result }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @ping_result.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /ping_results/1 or /ping_results/1.json
  def destroy
    @ping_result.destroy!

    respond_to do |format|
      format.html { redirect_to ping_results_path, notice: "Ping result was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_ping_result
      @ping_result = Current.user.ping_results.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def ping_result_params
      params.expect(ping_result: [ :target_url, :status, :response_time_ms, :http_status_code, :error_message ])
    end
end
