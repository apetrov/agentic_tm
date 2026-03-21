require "rails_helper"

RSpec.describe "Public API contract" do
  describe "duplicate creation attempts" do
    it "rejects creating a second project for the same normalized git repo" do
      Project.create!(name: "Planner", git_repo: "github.com/example/planner")

      post projects_path,
        params: {
          name: "Duplicate",
          git_repo: "https://github.com/example/planner.git"
        },
        as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Git repo has already been taken")
    end
  end

  describe "invalid updates" do
    it "rejects invalid project updates without persisting changes" do
      project = Project.create!(name: "Planner", description: "Agent planning space")

      patch project_path(project),
        params: { name: "" },
        as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Name can't be blank")
      expect(project.reload.name).to eq("Planner")
    end

    it "rejects invalid comment updates without persisting changes" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      task = epic.tasks.create!(title: "Build API", status: "todo")
      comment = task.comments.create!(author: "review-agent", body: "Ready for validation.")

      patch project_epic_task_comment_path(project, epic, task, comment),
        params: { body: "" },
        as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Body can't be blank")
      expect(comment.reload.body).to eq("Ready for validation.")
    end
  end

  describe "nested delete semantics" do
    it "deletes nested epics, tasks, and comments when deleting a project" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      task = epic.tasks.create!(title: "Build API", status: "todo")
      comment = task.comments.create!(author: "review-agent", body: "Ready for validation.")

      delete project_path(project), as: :json

      expect(response).to have_http_status(:no_content)
      expect(Project.exists?(project.id)).to be(false)
      expect(Epic.exists?(epic.id)).to be(false)
      expect(Task.exists?(task.id)).to be(false)
      expect(Comment.exists?(comment.id)).to be(false)
    end

    it "returns not found for nested task routes after deleting the parent epic" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      task = epic.tasks.create!(title: "Build API", status: "todo")
      comment = task.comments.create!(author: "review-agent", body: "Ready for validation.")

      delete project_epic_path(project, epic), as: :json

      expect(response).to have_http_status(:no_content)
      expect(Task.exists?(task.id)).to be(false)
      expect(Comment.exists?(comment.id)).to be(false)

      get project_epic_task_path(project, epic, task), as: :json

      expect(response).to have_http_status(404)
      expect(response.parsed_body.fetch("error")).to include("Couldn't find Epic")
    end
  end

  describe "nested error semantics" do
    it "returns not found when a nested comment is requested under the wrong task" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      task = epic.tasks.create!(title: "Build API", status: "todo")
      other_task = epic.tasks.create!(title: "Review API", status: "todo")
      comment = task.comments.create!(author: "review-agent", body: "Ready for validation.")

      get project_epic_task_comment_path(project, epic, other_task, comment), as: :json

      expect(response).to have_http_status(404)
      expect(response.parsed_body.fetch("error")).to include("Couldn't find Comment")
    end
  end
end
