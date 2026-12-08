class JobInvitationSummary
  attr_reader :invitation
  delegate :job, :accepted?, to: :invitation

  def initialize(invitation)
    @invitation = invitation
  end

  def state
    invitation.pending? && !invitation.actionable? ? "unavailable" : invitation.status
  end

  def label = state == "unavailable" ? "No Longer Open" : state.humanize

  def status_class
    return "status-available" if accepted?
    state == "pending" ? "status-warning" : "status-unavailable"
  end

  def explanation
    return "This job is no longer accepting applications. You can browse other open opportunities." if state == "unavailable"
    "This invitation has already been #{invitation.status}. You can review the posting or browse other open opportunities."
  end
end
