class Epic < ApplicationRecord
  STATUSES = %w[planned in_progress blocked done].freeze

  belongs_to :project
  has_many :tasks, dependent: :destroy

  validates :title, :status, presence: true
  validates :status, inclusion: { in: STATUSES }
end
