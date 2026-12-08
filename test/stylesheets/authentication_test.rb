require "test_helper"
require "sassc"

class AuthenticationStylesTest < ActiveSupport::TestCase
  test "authentication styles compile with the production Sass compressor" do
    styles = File.read(Rails.root.join("app/assets/stylesheets/_authentication.scss"))
    compiled = SassC::Engine.new(styles, style: :compressed).render
    assert_includes compiled, ".google-sign-in"
    assert_includes compiled, ".auth-shell"
  end
end
