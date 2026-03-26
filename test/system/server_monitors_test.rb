require "application_system_test_case"

class ServerMonitorsTest < ApplicationSystemTestCase
  setup do
    @user = users(:one)
    sign_in_as @user
  end

  test "expand button shows ping history and changes to Minimize" do
    visit monitors_path

    assert_text "Expand"
    assert_no_css "turbo-frame[id^='history_'] table"

    click_on "Expand"

    assert_text "Minimize"
    assert_css "turbo-frame[id^='history_'] table"
  end

  test "minimize button hides ping history and returns to Expand" do
    visit monitors_path

    click_on "Expand"
    assert_text "Minimize"

    click_on "Minimize"

    assert_text "Expand"
    assert_no_css "turbo-frame[id^='history_'] table:not([hidden])", wait: 2
  end
end
