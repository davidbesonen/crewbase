class Usr::SavedJobsComponent < ApplicationComponent
  def initialize(saved_jobs:, status:, query:, readable_job_ids: nil)
    @saved_jobs, @status, @query = saved_jobs, status, query
    @readable_job_ids = readable_job_ids
  end

  def redacted?(job) = job.invite_only? && !visible_job?(job)
  def title(job) = redacted?(job) ? "Unavailable Posting" : job.title

  def filtered?
    @status != "all" || @query.present?
  end

  def visible_job?(job)
    @readable_job_ids ? @readable_job_ids.include?(job.id) : job.publicly_visible?
  end
end
