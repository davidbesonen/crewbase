class Usr::JobInvitationInboxComponent < ApplicationComponent
  def initialize(received:, sent:, company: nil, status: nil, shareable_company_ids: [])
    @received = received
    @sent = sent
    @company = company
    @status = status
    @shareable_company_ids = shareable_company_ids
  end

  private

  attr_reader :received, :sent, :company, :status

  def sent_heading = status ? "#{status.humanize} Invitations" : "Sent"

  def status_label(invitation) = JobInvitationSummary.new(invitation).label
  def status_class(invitation) = JobInvitationSummary.new(invitation).status_class

  def shareable?(invitation) = invitation.actionable? && @shareable_company_ids.include?(invitation.job.company_id)

  def recipient_name(invitation)
    invitation.profile&.user&.full_name.presence || invitation.email
  end
end
