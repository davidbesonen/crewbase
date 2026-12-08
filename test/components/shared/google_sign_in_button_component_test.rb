require "test_helper"

class Shared::GoogleSignInButtonComponentTest < ViewComponent::TestCase
  test "Google sign-in uses a clearly labelled POST form and a decorative brand icon" do
    render_inline Shared::GoogleSignInButtonComponent.new
    assert_selector "form[method='post'][action='/users/auth/google_oauth2'][data-turbo='false']"
    assert_selector "button.google-sign-in", text: "Continue with Google"
    assert_selector "img[alt=''][aria-hidden='true']"
    assert_no_selector ".bi-google"
  end
end
