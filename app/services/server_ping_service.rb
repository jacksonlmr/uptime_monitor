require "net/http"
require "benchmark"

class ServerPingService
  NETWORK_ERRORS = [
    Errno::ECONNREFUSED,
    Errno::ECONNRESET,
    Errno::EHOSTUNREACH,
    Errno::ETIMEDOUT,
    Net::ReadTimeout,
    Net::OpenTimeout,
    SocketError,
    URI::InvalidURIError
  ].freeze

  def self.call(url, http: Net::HTTP, user: nil, monitor: nil)
    new(url, http: http, user: user, monitor: monitor).call
  end

  def initialize(url, http: Net::HTTP, user: nil, monitor: nil)
    @url = normalize_url(url)
    @http = http
    @user = user
    @monitor = monitor
  end

  def call
    elapsed_ms = 0.0
    http_status_code = 0
    status = false
    error_message = nil

    begin
      uri = URI.parse(@url)
      elapsed_ms = Benchmark.realtime do
        @response = @http.start(uri.host, uri.port,
                                use_ssl: uri.scheme == "https",
                                read_timeout: 10,
                                open_timeout: 5) do |http|
          http.get(uri.request_uri)
        end
      end * 1000

      http_status_code = @response.code.to_i
      status = http_status_code.between?(200, 399)
    rescue *NETWORK_ERRORS => e
      error_message = if e.is_a?(Net::ReadTimeout) || e.is_a?(Net::OpenTimeout)
        "Timeout: #{e.message}"
      else
        e.message
      end
    end

    PingResult.create!(
      target_url: @url,
      status: status,
      response_time_ms: elapsed_ms,
      http_status_code: http_status_code,
      error_message: error_message,
      user: @user,
      server_monitor: @monitor
    )
  end

  private

  def normalize_url(url)
    return url if url.match?(/\Ahttps?:\/\//i)
    "https://#{url}"
  end
end
