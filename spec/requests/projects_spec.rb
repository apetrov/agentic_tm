require "rails_helper"

RSpec.describe "Projects" do
  describe "GET /projects/:id" do
    it "returns project status with nested epics, tasks, and comments" do
      project = Project.create!(
        name: "Planner",
        description: "Agent planning space",
        git_repo: "https://github.com/example/planner.git"
      )
      epic = project.epics.create!(title: "Delivery", description: "Ship the API", status: "planned")
      task = epic.tasks.create!(title: "Build tasks API", description: "CRUD for tasks", status: "todo")
      comment = task.comments.create!(author: "review-agent", body: "Ready for validation.")

      get project_path(project), as: :json

      expect(response).to have_http_status(:ok)

      body = response.parsed_body
      expect(body.fetch("id")).to eq(project.id)
      expect(body.fetch("git_repo")).to eq("https://github.com/example/planner.git")

      epics = body.fetch("epics")
      expect(epics.length).to eq(1)
      expect(epics.first.fetch("id")).to eq(epic.id)

      tasks = epics.first.fetch("tasks")
      expect(tasks.length).to eq(1)
      expect(tasks.first.fetch("id")).to eq(task.id)

      comments = tasks.first.fetch("comments")
      expect(comments.length).to eq(1)
      expect(comments.first.fetch("id")).to eq(comment.id)
    end
  end

  describe "GET /projects/lookup" do
    it "returns the project status for a matching git repo" do
      project = Project.create!(
        name: "Planner",
        description: "Agent planning space",
        git_repo: "git@github.com:example/planner.git"
      )
      epic = project.epics.create!(title: "Delivery", description: "Ship the API", status: "planned")
      task = epic.tasks.create!(title: "Build tasks API", description: "CRUD for tasks", status: "todo")
      task.comments.create!(author: "review-agent", body: "Ready for validation.")

      get lookup_projects_path, params: { git_repo: project.git_repo }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.fetch("id")).to eq(project.id)
      expect(response.parsed_body.fetch("epics").length).to eq(1)
      expect(response.parsed_body.fetch("epics").first.fetch("tasks").length).to eq(1)
    end

    it "returns validation errors when git_repo is missing" do
      get lookup_projects_path

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Git repo can't be blank")
    end
  end
end
