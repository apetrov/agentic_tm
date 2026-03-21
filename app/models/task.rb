class Task < ApplicationRecord
  STATUSES = %w[todo in_progress blocked done].freeze

  belongs_to :epic
  has_many :comments, dependent: :destroy

  validates :title, :status, presence: true
  validates :status, inclusion: { in: STATUSES }
end
