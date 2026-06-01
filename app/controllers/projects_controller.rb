class ProjectsController < ApplicationController
  before_action :set_project, only: [ :show, :destroy ]

  def index
    @projects = Project.includes(:user, :versions).order(created_at: :desc)
  end

  def show
    @versions = @project.versions.includes(:user, archive_attachment: :blob)
  end

  def new
    @project = Project.new
  end

  def create
    @project = current_user.projects.build(project_params)

    if @project.save
      redirect_to @project, notice: "Project created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @project.destroy
    redirect_to projects_path, notice: "Project deleted."
  end

  private

  def set_project
    @project = Project.find(params[:id])
  end

  def project_params
    params.require(:project).permit(:name, :description)
  end
end
