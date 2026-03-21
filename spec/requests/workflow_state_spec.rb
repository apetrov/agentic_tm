require "rails_helper"

RSpec.describe "Workflow state validation" do
  let!(:project) { Project.create!(name: "Planner") }

  describe "epic statuses" do
    it "rejects invalid status values on create" do
      post project_epics_path(project),
        params: { title: "Delivery", status: "queued" },
        as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Status is not included in the list")
    end

    it "rejects invalid status values on update" do
      epic = project.epics.create!(title: "Delivery", status: "planned")

      patch project_epic_path(project, epic),
        params: { status: "queued" },
        as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Status is not included in the list")
      expect(epic.reload.status).to eq("planned")
    end
  end

  describe "task statuses" do
    it "rejects invalid status values on create" do
      epic = project.epics.create!(title: "Delivery", status: "planned")

      post project_epic_tasks_path(project, epic),
        params: { title: "Build tasks API", status: "queued" },
        as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Status is not included in the list")
    end

    it "rejects invalid status values on update" do
      epic = project.epics.create!(title: "Delivery", status: "planned")
      task = epic.tasks.create!(title: "Build tasks API", status: "todo")

      patch project_epic_task_path(project, epic, task),
        params: { status: "queued", lock_version: task.lock_version },
        as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Status is not included in the list")
      expect(task.reload.status).to eq("todo")
    end
  end
end
