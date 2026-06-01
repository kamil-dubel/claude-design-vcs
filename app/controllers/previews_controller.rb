class PreviewsController < ApplicationController
  # This controller streams arbitrary static design files (HTML/JS/CSS) for the
  # preview. It is GET-only and serves no Rails-rendered endpoints, so Rails'
  # CSRF / cross-origin-JavaScript protection (which 422s served .js files)
  # does not apply and must be skipped.
  skip_forgery_protection

  before_action :set_version

  # Streams a single file from the version's extracted directory so the design
  # can be previewed live in an iframe. Relative asset requests from the design
  # land here too (via the `*path` glob route).
  def serve
    unless @version.extracted?
      head :not_found
      return
    end

    requested = params[:path].presence || @version.entry_path
    full_path = File.expand_path(File.join(@version.extracted_dir, requested))

    # Re-check path traversal: the resolved path must stay inside the dir.
    unless full_path.start_with?("#{@version.extracted_dir}/") && File.file?(full_path)
      head :not_found
      return
    end

    # Allow our own iframe to frame the preview.
    response.headers.delete("X-Frame-Options")

    send_file full_path,
              type: Marcel::MimeType.for(Pathname.new(full_path), name: File.basename(full_path)),
              disposition: "inline"
  end

  private

  def set_version
    @version = Version.find(params[:id])
  end
end
