class Project < ApplicationRecord
  GIT_REPO_FORMAT_ERROR = "must be a repo identifier like github.com/user/project or an equivalent SSH/HTTPS remote".freeze

  has_many :epics, dependent: :destroy

  before_validation :normalize_git_repo

  validates :name, presence: true
  validates :git_repo, uniqueness: true, allow_nil: true
  validate :git_repo_must_be_normalizable

  scope :with_full_status, -> { includes(epics: { tasks: :comments }) }

  def self.normalize_git_repo(value)
    return if value.blank?

    repo = value.strip
    host, path =
      if repo.exclude?("://") && (match = repo.match(/\A(?:[^@]+@)?([^:\/]+):(.+)\z/))
        [match[1], match[2]]
      elsif repo.include?("://")
        uri = URI.parse(repo)
        [uri.host, uri.path]
      else
        repo.split("/", 2)
      end

    return if host.blank? || path.blank?

    normalized_path = path.delete_prefix("/").delete_suffix("/").delete_suffix(".git")
    return if normalized_path.blank?

    path_segments = normalized_path.split("/")
    return if path_segments.length != 2 || path_segments.any?(&:blank?)

    "#{host.downcase}/#{normalized_path.downcase}"
  rescue URI::InvalidURIError
    nil
  end

  private

  def normalize_git_repo
    return if git_repo.blank?

    normalized_git_repo = self.class.normalize_git_repo(git_repo)
    @git_repo_invalid = normalized_git_repo.nil?
    self.git_repo = normalized_git_repo || git_repo
  end

  def git_repo_must_be_normalizable
    return if git_repo.blank? || !@git_repo_invalid

    errors.add(:git_repo, GIT_REPO_FORMAT_ERROR)
  end
end
