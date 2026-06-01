class Project < ApplicationRecord
  belongs_to :user, optional: true
  has_many :versions, -> { order(number: :desc) }, dependent: :destroy

  validates :name, presence: true

  def latest_version
    versions.first
  end
end
