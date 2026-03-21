class Task < ApplicationRecord
  STATUSES = %w[todo in_progress blocked done].freeze
  PRIORITIES = %w[low medium high urgent].freeze
  STATUS_FILTER_ERROR = "Status must be one of: #{STATUSES.join(', ')}".freeze
  UPDATED_SINCE_FILTER_ERROR = "updated_since must be an ISO 8601 timestamp".freeze
  LABELS_FORMAT_ERROR = "must be an array of non-empty strings".freeze
  LOCK_VERSION_REQUIRED_ERROR = "lock_version is required for task updates".freeze

  belongs_to :epic
  has_many :comments, dependent: :destroy

  validates :title, :status, presence: true
  validates :title, uniqueness: { scope: :epic_id, case_sensitive: false }
  validates :status, inclusion: { in: STATUSES }
  validates :priority, inclusion: { in: PRIORITIES }, allow_nil: true
  validate :labels_must_be_string_array

  scope :ordered, -> { order(:created_at) }
  scope :with_status, ->(status) { where(status:) }
  scope :with_assignee, ->(assignee) { where(assignee:) }
  scope :updated_since, ->(timestamp) { where("updated_at >= ?", timestamp) }

  before_validation :normalize_labels_storage
  before_validation :normalize_title

  def labels
    parse_labels_value(self[:labels])
  end

  def labels=(value)
    @labels_invalid = !value.nil? && !value.is_a?(Array)
    self[:labels] =
      if value.nil?
        "[]"
      elsif value.is_a?(Array)
        JSON.generate(value)
      else
        value
      end
  end

  def as_json(options = {})
    super(options).merge("labels" => labels)
  end

  private

  def normalize_labels_storage
    self[:labels] = "[]" if self[:labels].nil?
  end

  def normalize_title
    self.title = title.to_s.strip.presence
  end

  def labels_must_be_string_array
    parsed_labels = parse_labels_value(self[:labels])
    return if !@labels_invalid && parsed_labels.is_a?(Array) && parsed_labels.all? { |label| label.is_a?(String) && label.present? }

    errors.add(:labels, LABELS_FORMAT_ERROR)
  end

  def parse_labels_value(value)
    return [] if value.nil? || value == ""
    return value if value.is_a?(Array)

    JSON.parse(value)
  rescue JSON::ParserError, TypeError
    nil
  end
end
