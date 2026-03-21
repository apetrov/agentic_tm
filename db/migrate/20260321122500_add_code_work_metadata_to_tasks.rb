class AddCodeWorkMetadataToTasks < ActiveRecord::Migration[8.1]
  def change
    change_table :tasks, bulk: true do |t|
      t.string :priority
      t.text :labels, null: false, default: "[]"
      t.string :branch_name
      t.string :pr_url
      t.string :commit_sha
    end
  end
end
