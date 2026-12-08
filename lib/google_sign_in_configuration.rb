# Credentials are selected as a pair: never combine two different OAuth clients.
class GoogleSignInConfiguration
  attr_reader :client_id, :client_secret

  def initialize(environment: ENV, credentials: Rails.application.credentials)
    if environment["GOOGLE_CLIENT_ID"].present? || environment["GOOGLE_CLIENT_SECRET"].present?
      @client_id = environment["GOOGLE_CLIENT_ID"]
      @client_secret = environment["GOOGLE_CLIENT_SECRET"]
    else
      @client_id = credentials.dig(:google, :client_id)
      @client_secret = credentials.dig(:google, :client_secret)
    end
  end

  def enabled?
    client_id.present? && client_secret.present?
  end
end
