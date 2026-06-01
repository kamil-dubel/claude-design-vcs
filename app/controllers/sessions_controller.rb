class SessionsController < ApplicationController
  skip_before_action :require_login

  def create
    auth = request.env["omniauth.auth"]
    email = auth&.info&.email

    unless User.allowed_email?(email)
      reset_session
      redirect_to root_path, alert: "Only @#{User::ALLOWED_DOMAIN} accounts are allowed."
      return
    end

    user = User.from_omniauth(auth)
    reset_session
    session[:user_id] = user.id
    redirect_to projects_path, notice: "Signed in as #{user.email}."
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "Signed out."
  end

  def failure
    redirect_to root_path, alert: "Sign-in failed. Please try again."
  end
end
