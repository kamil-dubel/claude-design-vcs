class VersionsController < ApplicationController
  before_action :set_project, only: [ :new, :create ]

  def new
    @version = @project.versions.build
  end

  def create
    @version = @project.versions.build(user: current_user)
    @version.archive.attach(version_params[:archive]) if version_params[:archive]

    if @version.save
      extract_archive(@version)
      redirect_to @project, notice: "Version v#{@version.number} uploaded."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    version = Version.find(params[:id])
    project = version.project
    version.destroy
    redirect_to project, notice: "Version deleted."
  end

  private

  def set_project
    @project = Project.find(params[:project_id])
  end

  def version_params
    params.fetch(:version, {}).permit(:archive)
  end

  def extract_archive(version)
    ArchiveExtractor.new(version).extract!
  rescue ArchiveExtractor::Error, Zip::Error => e
    Rails.logger.error("Failed to extract version #{version.id}: #{e.message}")
    flash[:alert] = "Uploaded file could not be extracted as a valid zip."
  end
end
