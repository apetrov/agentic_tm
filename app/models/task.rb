class Task < ApplicationRecord
  STATUSES = %w[todo in_progress blocked done].freeze
  STATUS_FILTER_ERROR = "Status must be one of: #{STATUSES.join(', ')}".freeze
  UPDATED_SINCE_FILTER_ERROR = "updated_since must be an ISO 8601 timestamp".freeze

  belongs_to :epic
  has_many :comments, dependent: :destroy

  validates :title, :status, presence: true
  validates :status, inclusion: { in: STATUSES }

  scope :ordered, -> { order(:created_at) }
  scope :with_status, ->(status) { where(status:) }
  scope :with_assignee, ->(assignee) { where(assignee:) }
  scope :updated_since, ->(timestamp) { where("updated_at >= ?", timestamp) }
end
