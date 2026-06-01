class HomeController < ApplicationController
  skip_before_action :require_login

  def index
    redirect_to projects_path if logged_in?
  end
end
