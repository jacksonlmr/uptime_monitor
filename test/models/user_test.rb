require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "valid with email and password" do
    user = User.new(email_address: "new@example.com", password: "password")
    assert user.valid?
  end

  test "invalid without email" do
    user = User.new(password: "password")
    assert_not user.valid?
  end

  test "email must be unique" do
    User.create!(email_address: "dupe@example.com", password: "password")
    dupe = User.new(email_address: "dupe@example.com", password: "password")
    assert_not dupe.valid?
  end
end
