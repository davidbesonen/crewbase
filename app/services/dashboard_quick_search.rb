# frozen_string_literal: true

class DashboardQuickSearch
  include Rails.application.routes.url_helpers

  MIN_QUERY_LENGTH = 2
  MAX_QUERY_LENGTH = 80
  RESULTS_PER_TYPE = 4

  def initialize(query, user: nil)
    @query = query.to_s.squish.first(MAX_QUERY_LENGTH)
    @user = user
  end

  def results
    return [] if query.length < MIN_QUERY_LENGTH

    company_results + job_results + person_results
  end

  private

  attr_reader :query, :user

  def pattern
    @pattern ||= "%#{ActiveRecord::Base.sanitize_sql_like(query)}%"
  end

  def company_results
    TouringMarketplace.companies(Company.visible_to(user))
      .where("name ILIKE ?", pattern)
      .order(Arel.sql("LOWER(name) ASC"))
      .limit(RESULTS_PER_TYPE)
      .pluck(:id, :name)
      .map do |id, name|
        { type: "company", label: name, meta: "Company", url: usr_company_path(id) }
      end
  end

  def job_results
    scope = TouringMarketplace.jobs(searchable_jobs)
      .left_joins(:company)
      .where("jobs.title ILIKE ?", pattern)
      .order(Arel.sql("LOWER(jobs.title) ASC"))

    results = scope
      .limit(RESULTS_PER_TYPE)
      .pluck("jobs.id", "jobs.title", "companies.name", "jobs.status", "jobs.audience")
      .map do |id, title, company_name, status, audience|
        context = []
        context << (company_name.presence || "Job")
        context << (status == "published" ? "Invite only" : status.humanize) if status != "published" || audience == "invite_only"
        { type: "job", label: title, meta: context.join(" · "), url: usr_job_path(id) }
      end

    matching_job_count = TouringMarketplace.jobs(Job.accepting_applications).where("jobs.title ILIKE ?", pattern).count
    return results if matching_job_count < 2

    results << {
      type: "job_collection",
      label: "#{query} — View jobs",
      meta: "#{matching_job_count} matching jobs",
      url: usr_jobs_path(q: { title_cont: query })
    }
  end

  def searchable_jobs
    public_jobs = Job.accepting_applications
    return public_jobs unless user

    public_jobs.or(Job.where(company_id: user.owned_companies.select(:id)))
  end

  def person_results
    TouringMarketplace.profiles(Profile.network_visible)
      .joins(:user)
      .where(
        "COALESCE(users.first_name, '') || ' ' || COALESCE(users.last_name, '') ILIKE ?",
        pattern
      )
      .order(Arel.sql("LOWER(users.first_name) ASC, LOWER(users.last_name) ASC"))
      .limit(RESULTS_PER_TYPE)
      .pluck("profiles.id", "users.first_name", "users.last_name")
      .map do |id, first_name, last_name|
        {
          type: "person",
          label: [ first_name, last_name ].compact_blank.join(" "),
          meta: "Person",
          url: usr_profile_path(id)
        }
      end
  end
end
