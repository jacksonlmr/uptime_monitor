json.extract! ping_result, :id, :target_url, :status, :response_time_ms, :http_status_code, :error_message, :created_at, :updated_at
json.url ping_result_url(ping_result, format: :json)
