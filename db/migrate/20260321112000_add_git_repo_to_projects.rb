class AddGitRepoToProjects < ActiveRecord::Migration[8.1]
  def change
    add_column :projects, :git_repo, :string
    add_index :projects, :git_repo, unique: true
  end
end
