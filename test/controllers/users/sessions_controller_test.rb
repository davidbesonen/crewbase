require "test_helper"

class Users::SessionsControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  self.fixture_table_names = []

  test "signing out twice is safe" do
    delete destroy_user_session_path
    assert_response :redirect
  end

  test "sign in offers both methods and accessible recovery links in a branded page" do
    previous = Rails.configuration.x.google_sign_in_enabled
    Rails.configuration.x.google_sign_in_enabled = true
    get new_user_session_path
    assert_response :success
    assert_select "main.auth-page"
    assert_select "h1", text: /Know Your Gigs/
    assert_select "h2", text: "Log In"
    assert_select "button.google-sign-in", text: "Continue with Google"
    assert_select "input[autocomplete='email']"
    assert_select "input[autocomplete='current-password']"
    assert_select "a[href='#{new_user_password_path}']", text: "Forgot password?"
    assert_select "a[href='#{new_user_registration_path}']", text: "Create an Account"
  ensure
    Rails.configuration.x.google_sign_in_enabled = previous
  end

  test "unconfigured Google sign in does not leave an orphan divider" do
    previous = Rails.configuration.x.google_sign_in_enabled
    Rails.configuration.x.google_sign_in_enabled = false
    get new_user_session_path
    assert_select ".google-sign-in", count: 0
    assert_select ".auth-divider", count: 0
    assert_select "input[type='submit'], button[type='submit']", minimum: 1
  ensure
    Rails.configuration.x.google_sign_in_enabled = previous
  end

  test "invalid credentials render the login page instead of raising" do
    User.create!(
      first_name: "Session",
      last_name: "User",
      email: "session-user@example.com",
      password: "password123"
    )

    assert_no_difference "Visit.count" do
      post user_session_path, params: {
        user: { email: "session-user@example.com", password: "incorrect" }
      }
    end

    assert_response :unprocessable_entity
    assert_select "h2", text: "Log In"
  end
end
