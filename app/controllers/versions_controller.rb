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
      # Land on the preview so the uploader can confirm — and, if the bundle
      # ships several HTML files, pick the right entry point right away.
      if @version.extracted?
        redirect_to version_preview_path(@version), notice: "Version v#{@version.number} uploaded."
      else
        redirect_to @project, notice: "Version v#{@version.number} uploaded."
      end
    else
      render :new, status: :unprocessable_entity
    end
  end

  # Sets which HTML file is the default entry point for a version. The value
  # must be one of the version's own HTML files (guards against pointing the
  # entry at an arbitrary path).
  def update_entry
    version = Version.find(params[:id])
    entry = params.require(:entry)

    if version.html_files.include?(entry)
      version.update!(entry_path: entry)
      redirect_to version_preview_path(version), notice: "Default entry set to #{entry}."
    else
      redirect_to version_preview_path(version), alert: "Unknown entry file."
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
