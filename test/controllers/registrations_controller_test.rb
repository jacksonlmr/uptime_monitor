require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "should get new without authentication" do
    get new_registration_url
    assert_response :success
  end

  test "creates user and signs in on valid submission" do
    assert_difference "User.count", 1 do
      post registration_url, params: {
        user: { email_address: "new@example.com", password: "password", password_confirmation: "password" }
      }
    end
    assert_redirected_to root_path
  end

  test "renders new with errors on invalid submission" do
    post registration_url, params: {
      user: { email_address: "", password: "password", password_confirmation: "password" }
    }
    assert_response :unprocessable_entity
  end

  test "renders new when passwords do not match" do
    post registration_url, params: {
      user: { email_address: "new@example.com", password: "password", password_confirmation: "wrong" }
    }
    assert_response :unprocessable_entity
  end

  test "redirects authenticated users away from new" do
    sign_in_as users(:one)
    get new_registration_url
    assert_redirected_to root_path
  end
end
