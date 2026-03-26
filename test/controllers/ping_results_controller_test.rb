require "test_helper"

class PingResultsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    sign_in_as @user
    @ping_result = ping_results(:up)
  end

  test "unauthenticated user is redirected to login" do
    sign_out
    get ping_results_url
    assert_redirected_to new_session_path
  end

  test "should get index" do
    get ping_results_url
    assert_response :success
  end

  test "index only shows current user's results" do
    other_user = User.create!(email_address: "other@example.com", password: "password")
    other_result = PingResult.create!(target_url: "https://other-private.example.com", response_time_ms: 0.0, user: other_user)

    get ping_results_url
    assert_not_includes response.body, "other-private.example.com"
  ensure
    other_result.destroy
    other_user.destroy
  end

  test "should get new" do
    get new_ping_result_url
    assert_response :success
  end

  test "create action calls ServerPingService and redirects to index" do
    # ServerPingService handles any errors internally and always creates a record
    assert_difference "PingResult.count", 1 do
      post ping_results_url, params: { ping_result: { target_url: "https://example.com" } }
    end
    assert_redirected_to ping_results_url
  end

  test "should show ping_result" do
    get ping_result_url(@ping_result)
    assert_response :success
  end

  test "cannot access another user's ping result" do
    other_user = User.create!(email_address: "other@example.com", password: "password")
    other_result = PingResult.create!(target_url: "https://other.example.com", response_time_ms: 0.0, user: other_user)

    get ping_result_url(other_result)
    assert_response :not_found
  ensure
    other_result.destroy
    other_user.destroy
  end

  test "should get edit" do
    get edit_ping_result_url(@ping_result)
    assert_response :success
  end

  test "should update ping_result" do
    patch ping_result_url(@ping_result), params: { ping_result: { target_url: @ping_result.target_url } }
    assert_redirected_to ping_result_url(@ping_result)
  end

  test "should destroy ping_result" do
    assert_difference("PingResult.count", -1) do
      delete ping_result_url(@ping_result)
    end

    assert_redirected_to ping_results_url
  end

  test "should not update ping_result with invalid params" do
    patch ping_result_url(@ping_result), params: { ping_result: { target_url: "" } }
    assert_response :unprocessable_entity
  end

  test "index orders results by created_at descending" do
    older = PingResult.create!(target_url: "https://older.example.com", response_time_ms: 0.0, created_at: 1.hour.ago, user: @user)
    newer = PingResult.create!(target_url: "https://newer.example.com", response_time_ms: 0.0, created_at: 1.hour.from_now, user: @user)

    get ping_results_url

    assert response.body.index("newer.example.com") < response.body.index("older.example.com")
  ensure
    older.destroy
    newer.destroy
  end
end
