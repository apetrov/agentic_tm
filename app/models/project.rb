class Project < ApplicationRecord
  has_many :epics, dependent: :destroy

  before_validation :normalize_git_repo

  validates :name, presence: true
  validates :git_repo, uniqueness: true, allow_nil: true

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

    "#{host.downcase}/#{normalized_path.downcase}"
  rescue URI::InvalidURIError
    nil
  end

  private

  def normalize_git_repo
    self.git_repo = self.class.normalize_git_repo(git_repo)
  end
end
