class Version < ApplicationRecord
  belongs_to :project
  belongs_to :user, optional: true
  has_one_attached :archive

  before_create :assign_number
  after_destroy_commit :remove_extracted_files

  validates :archive, presence: true

  # Absolute path of the directory the archive was extracted into.
  def extracted_dir
    Rails.root.join("storage", "extracted", id.to_s)
  end

  def extracted?
    entry_path.present? && File.directory?(extracted_dir)
  end

  # All HTML files inside the extracted directory, relative to it, shallowest
  # first. These are the candidate entry points a user can pick from — design
  # bundles often ship several (e.g. index.html + a standalone/titled variant),
  # and the auto-detected default is not always the intended one.
  def html_files
    return [] unless File.directory?(extracted_dir)

    Dir.glob("**/*.html", base: extracted_dir).sort_by { |p| [ p.count("/"), p.length ] }
  end

  private

  def assign_number
    self.number = (project.versions.maximum(:number) || 0) + 1
  end

  def remove_extracted_files
    FileUtils.rm_rf(extracted_dir)
  end
end
