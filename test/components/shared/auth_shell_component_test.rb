require "test_helper"

class Shared::AuthShellComponentTest < ViewComponent::TestCase
  test "account pages share a named landmark and explicit content slots" do
    render_inline(Shared::AuthShellComponent.new) do |shell|
      shell.with_wordmark { "KnowShow" }
      shell.with_panel { "Account form" }
    end
    assert_selector "main.auth-page"
    assert_selector "h1", text: /Know Your Gigs\.\s+Own The Show\./
    assert_text "Account form"
    assert_selector "a[aria-label='KnowShow home'][href='/']"
  end
end
