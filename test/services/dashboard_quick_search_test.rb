require "test_helper"

class DashboardQuickSearchTest < ActiveSupport::TestCase
  self.fixture_table_names = []

  test "company search respects membership and immediately reflects visibility changes" do
    original_cache = Rails.cache
    Rails.cache = ActiveSupport::Cache::MemoryStore.new
    owner = User.create!(first_name: "Search", last_name: "Owner", email: "search-owner@example.com", password: "password123")
    company = Company.create!(name: "Private Search Studio", contact_email: "search@example.com",
      industries: [ Industry.create!(name: "Search privacy") ], is_public: false)
    company.company_assignments.create!(user: owner, role: "owner")

    assert_empty DashboardQuickSearch.new("Private Search").results
    assert_includes DashboardQuickSearch.new("Private Search", user: owner).results.map { |row| row[:label] }, company.name
    company.update!(is_public: true)
    assert_includes DashboardQuickSearch.new("Private Search").results.map { |row| row[:label] }, company.name
    company.update!(is_public: false)
    assert_empty DashboardQuickSearch.new("Private Search").results
  ensure
    Rails.cache = original_cache
  end

  test "search omits expired openings and unfinished profiles" do
    company = Company.create!(name: "Search Audio", contact_email: "audio@example.com",
      industries: [ Industry.create!(name: "Audio discovery") ])
    create_job(company:, title: "Searchable Audio").update!(application_deadline: 1.minute.ago)
    user = User.create!(first_name: "Searchable", last_name: "Person", email: "unfinished@example.com", password: "password123")
    user.profiles.create!(profile_type: "user")

    assert_empty DashboardQuickSearch.new("Searchable").results
  end

  test "adds a filtered jobs link after individual results when several jobs match" do
    industry = Industry.create!(name: "Music")
    company = Company.create!(
      name: "Sound Stage",
      contact_email: "jobs@sound-stage.example",
      industries: [ industry ]
    )
    matching_jobs = [
      create_job(company:, title: "Music Producer"),
      create_job(company:, title: "Associate Music Producer")
    ]

    results = DashboardQuickSearch.new("Music Producer").results
    individual_results = results.select { |result| matching_jobs.map(&:title).include?(result.fetch(:label)) }
    view_jobs_result = results.find { |result| result[:type] == "job_collection" }

    assert_equal 2, individual_results.size
    assert_equal(
      {
        type: "job_collection",
        label: "Music Producer — View jobs",
        meta: "2 matching jobs",
        url: Rails.application.routes.url_helpers.usr_jobs_path(q: { title_cont: "Music Producer" })
      },
      view_jobs_result
    )
    assert_operator results.index(view_jobs_result), :>, individual_results.map { |result| results.index(result) }.max
  end

  test "does not add a filtered jobs link for a single matching job" do
    industry = Industry.create!(name: "Music")
    company = Company.create!(
      name: "Solo Sound",
      contact_email: "jobs@solo-sound.example",
      industries: [ industry ]
    )
    create_job(company:, title: "Music Producer")
    create_job(company:, title: "Music Producer (Draft)", status: :draft)
    create_job(company:, title: "Music Producer (Closed)", is_active: false)

    results = DashboardQuickSearch.new("Music Producer").results

    assert_not results.any? { |result| result[:type] == "job_collection" }
  end

  test "owners can find their own private and draft postings without exposing them to others" do
    owner = User.create!(first_name: "Search", last_name: "Owner", email: "posting-search@example.com", password: "password123")
    company = Company.create!(name: "Touring Search", contact_email: owner.email, industries: [ Industry.music_touring! ])
    company.company_assignments.create!(user: owner, role: "owner")
    private_job = create_job(company: company, title: "Hidden Touring Need")
    private_job.update!(audience: :invite_only)
    draft = create_job(company: company, title: "Hidden Touring Draft", status: :draft)
    results = DashboardQuickSearch.new("Hidden Touring", user: owner).results
    assert_includes results.map { |result| result[:label] }, private_job.title
    assert_includes results.map { |result| result[:label] }, draft.title
    assert_not results.any? { |result| result[:type] == "job_collection" }
    assert_empty DashboardQuickSearch.new("Hidden Touring").results
  end

  private

  def create_job(company:, title:, status: :published, is_active: true)
    company.jobs.create!(
      title:,
      description: "Produce music for a live event.",
      workplace_type: :on_site,
      employment_type: :contract,
      status:,
      is_active:,
      published_at: status == :published ? Time.current : nil
    )
  end
end
