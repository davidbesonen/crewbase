require "application_system_test_case"

class AccountConsistencyTest < ApplicationSystemTestCase
  self.fixture_table_names = []

  test "public account screens share readable layouts in both themes and on mobile" do
    paths = { signup: new_user_registration_path, recovery: new_user_password_path, reset: edit_user_password_path(reset_password_token: "invalid-token") }
    [ "light", "dark" ].each do |theme|
      [ 1440, 390 ].each do |width|
        page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: width, height: 1000, deviceScaleFactor: 1, mobile: width < 600)
        paths.each do |name, path|
          visit path
          page.execute_script("localStorage.setItem('crewbase.theme', arguments[0])", theme)
          page.refresh
          assert_selector "html[data-bs-theme='#{theme}'] main.auth-page .auth-panel"
          assert_selector ".auth-panel h2"
          assert_operator page.evaluate_script("document.documentElement.scrollWidth"), :<=, width
          assert_operator find(".auth-panel .auth-submit").native.rect.height, :>=, 44
          page.save_screenshot("/private/tmp/knowshow-account-#{name}-#{theme}-#{width}.png")
        end
      end
    end
  ensure
    page.execute_script("localStorage.removeItem('crewbase.theme')")
    page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end
end
