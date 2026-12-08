require "application_system_test_case"

class SignInDesignTest < ApplicationSystemTestCase
  self.fixture_table_names = []

  test "sign in stays readable and usable in both themes on desktop and mobile" do
    previous = Rails.configuration.x.google_sign_in_enabled
    Rails.configuration.x.google_sign_in_enabled = true
    [ "light", "dark" ].each do |theme|
      [ 1440, 390 ].each do |width|
        page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: width, height: 950, deviceScaleFactor: 1, mobile: width < 600)
        visit new_user_session_path
        page.execute_script("localStorage.setItem('crewbase.theme', arguments[0])", theme)
        page.refresh
        assert_selector "html[data-bs-theme='#{theme}']"
        assert_button "Continue with Google"
        assert_field "Email"
        assert_field "Password"
        assert_link "Forgot password?"
        assert_link "Create an Account"
        assert_operator page.evaluate_script("document.documentElement.scrollWidth"), :<=, width
        assert page.evaluate_script("document.querySelector('.google-sign-in img').naturalWidth > 0")
        find_field("Email").send_keys(:tab)
        assert_equal "user_password", page.evaluate_script("document.activeElement.id")
        page.save_screenshot("/private/tmp/knowshow-signin-#{theme}-#{width}.png")
      end
    end
  ensure
    Rails.configuration.x.google_sign_in_enabled = previous
    page.execute_script("localStorage.removeItem('crewbase.theme')")
    page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
    # Chrome 158 rejects Capybara 3.40's wildcard-origin cleanup. Closing this
    # isolated browser clears all its storage without weakening test isolation.
    page.driver.quit
  end
end
