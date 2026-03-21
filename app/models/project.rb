class Project < ApplicationRecord
  has_many :epics, dependent: :destroy

  validates :name, presence: true
  validates :git_repo, uniqueness: true, allow_nil: true

  scope :with_full_status, -> { includes(epics: { tasks: :comments }) }
end
