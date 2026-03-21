class NormalizeProjectGitRepos < ActiveRecord::Migration[8.1]
  class MigrationProject < ApplicationRecord
    self.table_name = "projects"
  end

  def up
    MigrationProject.find_each do |project|
      normalized_git_repo = normalize_git_repo(project.git_repo)
      next if normalized_git_repo == project.git_repo

      project.update_columns(git_repo: normalized_git_repo)
    end
  end

  def down; end

  private

  def normalize_git_repo(value)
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
end
