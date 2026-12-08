require "test_helper"

class Users::OmniauthCallbacksControllerTest < ActionDispatch::IntegrationTest
  self.fixture_table_names = []

  setup do
    @previous_mode = OmniAuth.config.test_mode
    @previous_auth = OmniAuth.config.mock_auth[:google_oauth2]
    OmniAuth.config.test_mode = true
    OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new(
      provider: "google_oauth2", uid: "callback-subject",
      info: { email: "callback@example.com", email_verified: true, first_name: "Alex", last_name: "Bennett" }
    )
  end

  teardown do
    OmniAuth.config.test_mode = @previous_mode
    OmniAuth.config.mock_auth[:google_oauth2] = @previous_auth
  end

  test "Google signup signs in and starts onboarding" do
    assert_difference [ "User.count", "Profile.count" ], 1 do
      get user_google_oauth2_omniauth_callback_path
    end
    assert_redirected_to usr_onboarding_path
    get usr_onboarding_path
    assert_response :success
  end

  test "unverified Google account returns an actionable error" do
    OmniAuth.config.mock_auth[:google_oauth2].info.email_verified = false
    assert_no_difference "User.count" do
      get user_google_oauth2_omniauth_callback_path
    end
    assert_redirected_to new_user_session_path
    assert_match "could not be completed", flash[:alert]
  end

  test "Google cancellation returns to login" do
    OmniAuth.config.mock_auth[:google_oauth2] = :access_denied
    get user_google_oauth2_omniauth_callback_path
    assert_redirected_to new_user_session_path
    assert_match "canceled", flash[:alert]
  end
end
