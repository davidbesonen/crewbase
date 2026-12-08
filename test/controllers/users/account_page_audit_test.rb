require "test_helper"

class Users::AccountPageAuditTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  self.fixture_table_names = []

  test "demo password recovery does not promise an email that cannot be sent" do
    original = Rails.configuration.x.demo_mode
    Rails.configuration.x.demo_mode = true
    get new_user_password_path
    assert_response :success
    assert_select ".alert", text: /unavailable in this demo/
    assert_select ".auth-panel__heading", text: /Enter your account email/, count: 0
    assert_select "form[action='#{user_password_path}']", count: 0
    assert_select "a[href='#{new_user_session_path}']", text: "Back to Log In"
  ensure
    Rails.configuration.x.demo_mode = original
  end

  test "public authentication pages render" do
    get new_user_session_path
    assert_response :success
    assert_select "h2", text: "Log In"

    get new_user_registration_path
    assert_response :success
    assert_select "h2", text: "Sign Up"
    assert_select "main.auth-page .auth-panel"

    get new_user_password_path
    assert_response :success
    assert_select "h2", text: "Forgot Your Password?"
    assert_select "main.auth-page .auth-panel"

    get edit_user_password_path(reset_password_token: "invalid-token")
    assert_response :success
    assert_select "h2", text: "Change Your Password"
    assert_select "main.auth-page .auth-panel"
  end

  test "account edit page renders for a signed in user" do
    user = User.create!(
      first_name: "Account",
      last_name: "Owner",
      email: "account-owner@example.com",
      password: "password123"
    )
    sign_in user, scope: :user

    get edit_user_registration_path

    assert_response :success
    assert_select "form[action='#{user_registration_path}']"
  end

  test "marketing homepage and health check remain public while dashboard requires authentication" do
    get root_path
    assert_response :success
    assert_select "[data-marketing-homepage]"

    get usr_dashboards_path
    assert_redirected_to new_user_session_path

    get rails_health_check_path
    assert_response :success
  end
end
