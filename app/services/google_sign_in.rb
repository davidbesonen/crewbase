# OmniAuth verifies Google's response and state before this account workflow runs.
class GoogleSignIn
  class InvalidIdentity < StandardError; end

  def initialize(auth)
    @auth = auth
  end

  def call
    validate_identity!
    User.transaction do
      user = User.find_by(provider: "google_oauth2", uid: @auth.uid) ||
        User.find_or_initialize_by(email: @auth.info.email.strip.downcase)
      user.with_lock do
        validate_account!(user)
        user.provider = "google_oauth2"
        user.uid = @auth.uid
        user.first_name ||= @auth.info.first_name
        user.last_name ||= @auth.info.last_name
        user.password = Devise.friendly_token(32) if user.new_record?
        user.save!
        role = Role.find_by(name: "user")
        user.assignments.find_or_create_by!(role: role) if role
        user.profiles.find_or_create_by!(profile_type: "user")
      end
      user
    end
  end

  private

  def validate_identity!
    return if @auth&.provider == "google_oauth2" && @auth.uid.present? &&
      @auth.info&.email.present? && @auth.info.email_verified == true

    raise InvalidIdentity, "A verified Google email is required."
  end

  def validate_account!(user)
    conflicting_identity = user.provider.present? &&
      (user.provider != "google_oauth2" || user.uid != @auth.uid)
    raise InvalidIdentity, "This account cannot use this Google identity." if conflicting_identity || user.restricted_at?
  end
end
