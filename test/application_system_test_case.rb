require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]

  def after_teardown
    # Chrome 158 rejects Capybara 3.40's wildcard-origin storage reset. Closing
    # each isolated browser clears all storage and prevents cross-test leakage.
    page.driver.quit
  ensure
    super
  end
end
