require "zip"

# Extracts an uploaded design zip into a per-version directory and detects the
# entry HTML file to use for the live preview.
#
#   ArchiveExtractor.new(version).extract!
#
# Safety:
# - Guards against zip-slip: any entry whose resolved path escapes the target
#   directory is skipped.
# - Skips symlinks and directory entries.
class ArchiveExtractor
  class Error < StandardError; end

  MAX_ENTRY_SIZE = 50.megabytes

  def initialize(version)
    @version = version
  end

  def extract!
    raise Error, "version has no attached archive" unless @version.archive.attached?

    target = @version.extracted_dir
    FileUtils.rm_rf(target)
    FileUtils.mkdir_p(target)

    @version.archive.open do |file|
      Zip::File.open(file.path) do |zip|
        zip.each { |entry| write_entry(entry, target) }
      end
    end

    entry = detect_entry_path(target)
    @version.update!(entry_path: entry)
    entry
  end

  private

  def write_entry(entry, target)
    return unless entry.file?
    return if entry.name.include?("..") # quick reject before resolving

    dest = File.expand_path(File.join(target, entry.name))
    unless dest.start_with?("#{target}/")
      Rails.logger.warn("ArchiveExtractor: skipping out-of-bounds entry #{entry.name.inspect}")
      return
    end

    raise Error, "entry too large: #{entry.name}" if entry.size > MAX_ENTRY_SIZE

    FileUtils.mkdir_p(File.dirname(dest))
    File.binwrite(dest, entry.get_input_stream(&:read))
  end

  # Prefer a root index.html; otherwise the shallowest .html file. If everything
  # is wrapped in a single top-level folder, look inside it too.
  def detect_entry_path(target)
    html_files = Dir.glob("**/*.html", base: target).sort_by { |p| [ p.count("/"), p.length ] }
    return nil if html_files.empty?

    html_files.find { |p| File.basename(p).casecmp?("index.html") } || html_files.first
  end
end
