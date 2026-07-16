class PreviewsController < ApplicationController
  # This controller streams arbitrary static design files (HTML/JS/CSS) for the
  # preview. It is GET-only and serves no Rails-rendered endpoints, so Rails'
  # CSRF / cross-origin-JavaScript protection (which 422s served .js files)
  # does not apply and must be skipped.
  skip_forgery_protection

  # The preview page renders full-screen chrome (topbar + iframe), not the app
  # shell. `serve` streams files and renders no layout, so this is harmless there.
  layout "preview"

  before_action :set_version

  # Renders the preview chrome: a topbar with an entry-file switcher, framing
  # the selected design file in an iframe.
  def show
    unless @version.extracted?
      redirect_to @version.project, alert: "This version has no previewable files."
      return
    end

    # `entry` lets the topbar switcher frame a different file without changing
    # the stored default; fall back to the version's default entry.
    requested = params[:entry].presence
    @entry = @version.html_files.include?(requested) ? requested : @version.entry_path
  end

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

    # Never let the browser reuse an old design file: version dirs are keyed by
    # id so URLs differ per upload, but a stale intermediary/back-forward cache
    # can still serve the previous bytes. Force a fresh fetch every time.
    response.headers["Cache-Control"] = "no-store, must-revalidate"

    send_file full_path,
              type: Marcel::MimeType.for(Pathname.new(full_path), name: File.basename(full_path)),
              disposition: "inline"
  end

  private

  def set_version
    @version = Version.find(params[:id])
  end
end
