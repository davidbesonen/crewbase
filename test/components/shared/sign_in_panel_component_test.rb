require "test_helper"

class Shared::SignInPanelComponentTest < ViewComponent::TestCase
  test "optional account features are omitted when unavailable" do
    render_inline Shared::SignInPanelComponent.new(resource: User.new, resource_name: :user,
      rememberable: false, recoverable: false, registerable: false)
    assert_selector "form[action='/users/sign_in']"
    assert_no_selector ".auth-divider"
    assert_no_selector "input[type='checkbox']"
    assert_no_link "Forgot password?"
    assert_no_link "Create an Account"
  end

  test "Google slot is separated from the email form" do
    render_inline(Shared::SignInPanelComponent.new(resource: User.new, resource_name: :user,
      rememberable: true, recoverable: true, registerable: true)) do |panel|
      panel.with_google_button { "Google login" }
    end
    assert_text "Google login"
    assert_selector ".auth-divider", text: "or continue with email"
    assert_selector "input[name='user[remember_me]']", visible: :all
    assert_link "Forgot password?"
    assert_link "Create an Account"
  end
end
