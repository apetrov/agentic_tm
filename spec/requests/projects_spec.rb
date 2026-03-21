require "rails_helper"

RSpec.describe "Projects" do
  describe "GET /projects/:id" do
    it "returns project status with nested epics and tasks" do
      project = Project.create!(name: "Planner", description: "Agent planning space")
      epic = project.epics.create!(title: "Delivery", description: "Ship the API", status: "planned")
      task = epic.tasks.create!(title: "Build tasks API", description: "CRUD for tasks", status: "todo")

      get project_path(project), as: :json

      expect(response).to have_http_status(:ok)

      body = response.parsed_body
      expect(body.fetch("id")).to eq(project.id)

      epics = body.fetch("epics")
      expect(epics.length).to eq(1)
      expect(epics.first.fetch("id")).to eq(epic.id)

      tasks = epics.first.fetch("tasks")
      expect(tasks.length).to eq(1)
      expect(tasks.first.fetch("id")).to eq(task.id)
    end
  end
end
