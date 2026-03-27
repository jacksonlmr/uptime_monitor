module PingResultsHelper
  def ping_status_text(result)
    result.status? ? "Up" : "Down"
  end

  def ping_http_status_or_error(result)
    result.error_message.presence || result.http_status_code
  end
end
