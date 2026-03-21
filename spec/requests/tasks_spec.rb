require "rails_helper"

RSpec.describe "Tasks" do
  describe "GET /projects/:project_id/epics/:epic_id/tasks" do
    it "filters tasks by status" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      matching_task = epic.tasks.create!(title: "Build API", status: "todo")
      epic.tasks.create!(title: "Review API", status: "done")

      get project_epic_tasks_path(project, epic), params: { status: "todo" }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.pluck("id")).to eq([matching_task.id])
    end

    it "filters tasks by assignee" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      matching_task = epic.tasks.create!(title: "Build API", status: "todo", assignee: "builder-agent")
      epic.tasks.create!(title: "Review API", status: "todo", assignee: "review-agent")

      get project_epic_tasks_path(project, epic), params: { assignee: "builder-agent" }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.pluck("id")).to eq([matching_task.id])
    end

    it "filters tasks by updated_since" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      older_task = epic.tasks.create!(title: "Build API", status: "todo")
      newer_task = epic.tasks.create!(title: "Review API", status: "todo")
      older_task.update_columns(updated_at: Time.zone.parse("2026-03-20T10:00:00Z"))
      newer_task.update_columns(updated_at: Time.zone.parse("2026-03-21T10:00:00Z"))

      get project_epic_tasks_path(project, epic),
        params: { updated_since: "2026-03-21T00:00:00Z" }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.pluck("id")).to eq([newer_task.id])
    end

    it "combines status and assignee filters" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      matching_task = epic.tasks.create!(title: "Build API", status: "in_progress", assignee: "builder-agent")
      epic.tasks.create!(title: "Blocked API", status: "blocked", assignee: "builder-agent")
      epic.tasks.create!(title: "Review API", status: "in_progress", assignee: "review-agent")

      get project_epic_tasks_path(project, epic),
        params: { status: "in_progress", assignee: "builder-agent" }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.pluck("id")).to eq([matching_task.id])
    end

    it "returns validation errors for invalid status filters" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      epic.tasks.create!(title: "Build API", status: "todo")

      get project_epic_tasks_path(project, epic), params: { status: "queued" }

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include(Task::STATUS_FILTER_ERROR)
    end

    it "returns validation errors for invalid updated_since filters" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      epic.tasks.create!(title: "Build API", status: "todo")

      get project_epic_tasks_path(project, epic), params: { updated_since: "not-a-timestamp" }

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include(Task::UPDATED_SINCE_FILTER_ERROR)
    end
  end
end
