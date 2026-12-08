require "test_helper"

class GoogleSignInConfigurationTest < ActiveSupport::TestCase
  test "environment credentials take precedence over encrypted credentials" do
    config = GoogleSignInConfiguration.new(environment: { "GOOGLE_CLIENT_ID" => "hosted-id", "GOOGLE_CLIENT_SECRET" => "hosted-secret" }, credentials: { google: { client_id: "local-id", client_secret: "local-secret" } })
    assert config.enabled?
    assert_equal "hosted-id", config.client_id
    assert_equal "hosted-secret", config.client_secret
  end

  test "incomplete environment credentials do not mix with a different local client" do
    config = GoogleSignInConfiguration.new(environment: { "GOOGLE_CLIENT_ID" => "hosted-id" }, credentials: { google: { client_id: "local-id", client_secret: "local-secret" } })
    assert_not config.enabled?
  end

  test "local credentials remain supported and absent credentials disable the button" do
    assert GoogleSignInConfiguration.new(environment: {}, credentials: { google: { client_id: "local-id", client_secret: "local-secret" } }).enabled?
    assert_not GoogleSignInConfiguration.new(environment: {}, credentials: {}).enabled?
  end
end
