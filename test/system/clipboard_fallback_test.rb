require "application_system_test_case"

class ClipboardFallbackTest < ApplicationSystemTestCase
  include Warden::Test::Helpers
  self.fixture_table_names = []

  test "copying a posting link still helps when clipboard access is denied" do
    owner = User.create!(first_name: "Copy", last_name: "Owner", email: "copy-owner@example.com", password: "password123")
    owner.roles << Role.find_or_create_by!(name: "user")
    owner.profiles.create!(profile_type: "user", completed_at: Time.current)
    owner.visits.create!
    company = Company.create!(name: "Copy Productions", contact_email: owner.email, industries: [ Industry.music_touring! ])
    company.company_assignments.create!(user: owner, role: "owner")
    job = company.jobs.create!(title: "Copyable Touring Role", description: "Touring production work.", status: :published, is_active: true, workplace_type: :on_site, employment_type: :contract)
    login_as owner, scope: :user
    visit usr_job_path(job)
    page.execute_script("Object.defineProperty(navigator, 'clipboard', { configurable: true, value: { writeText: async () => { throw new Error('Denied'); } } })")
    within "[data-job-invitation-tools]" do
      click_button "Copy link"
      assert_button "Copy Manually"
      assert_equal find("[data-clipboard-target='source']").value.length, page.evaluate_script("document.activeElement.selectionEnd")
    end
  ensure
    Warden.test_reset!
  end
end
