require "test_helper"

class UserTest < ActiveSupport::TestCase
  self.fixture_table_names = []

  test "Google creates a claimable user profile only from verified identity" do
    user = User.from_google(google_auth)

    assert user.persisted?
    assert_equal "google_oauth2", user.provider
    assert_equal "google-subject", user.uid
    assert_equal "user", user.user_profile.profile_type
    assert_equal 1, user.profiles.count
    assert_equal user, User.from_google(google_auth)
    assert_equal 1, user.reload.profiles.count
  end

  test "Google links an existing account without changing its password" do
    user = User.create!(email: "google-test@example.com", first_name: "Alex", last_name: "Bennett", password: "Original-password-123")
    digest = user.encrypted_password

    assert_equal user, User.from_google(google_auth)
    assert_equal digest, user.reload.encrypted_password
    assert user.valid_password?("Original-password-123")
  end

  test "Google rejects unverified and missing identities without creating users" do
    [ google_auth(verified: false), google_auth(email: nil), google_auth(uid: nil) ].each do |auth|
      assert_no_difference "User.count" do
        assert_raises(GoogleSignIn::InvalidIdentity) { User.from_google(auth) }
      end
    end
  end

  test "Google cannot replace a different linked identity" do
    user = User.create!(email: "google-test@example.com", first_name: "Alex", last_name: "Bennett", password: "Original-password-123", provider: "google_oauth2", uid: "another-subject")

    assert_raises(GoogleSignIn::InvalidIdentity) { User.from_google(google_auth) }
    assert_equal "another-subject", user.reload.uid
  end

  test "restricted users cannot sign in through Google" do
    user = User.create!(email: "google-test@example.com", first_name: "Alex", last_name: "Bennett", password: "Original-password-123", restricted_at: Time.current)

    assert_raises(GoogleSignIn::InvalidIdentity) { User.from_google(google_auth) }
    assert_nil user.reload.provider
  end

  private

  def google_auth(email: "google-test@example.com", uid: "google-subject", verified: true)
    OmniAuth::AuthHash.new(provider: "google_oauth2", uid: uid,
      info: { email: email, email_verified: verified, first_name: "Alex", last_name: "Bennett" })
  end
end
