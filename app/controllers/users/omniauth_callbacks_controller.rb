# frozen_string_literal: true

class Users::OmniauthCallbacksController < Devise::OmniauthCallbacksController
  def google_oauth2
    @user = User.from_google(request.env["omniauth.auth"])

    if @user.persisted? && @user.active_for_authentication?
      sign_in_and_redirect @user, event: :authentication
      set_flash_message(:notice, :success, kind: "Google") if is_navigational_format?
    else
      redirect_to new_user_session_path, alert: "Google sign-in failed."
    end
  rescue GoogleSignIn::InvalidIdentity, ActiveRecord::RecordInvalid
    redirect_to new_user_session_path, alert: "Google sign-in could not be completed. Try your email and password or another Google account."
  end

  def failure
    redirect_to new_user_session_path, alert: "Google sign-in was canceled."
  end
end
