require "rails_helper"

RSpec.describe "Tasks" do
  describe "task metadata" do
    it "creates tasks with code-work metadata" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")

      post project_epic_tasks_path(project, epic),
        params: {
          title: "Build API",
          status: "todo",
          priority: "high",
          labels: ["backend", "api"],
          branch_name: "codex/build-api",
          pr_url: "https://github.com/example/planner/pull/12",
          commit_sha: "abc1234def5678"
        },
        as: :json

      expect(response).to have_http_status(:created)
      expect(response.parsed_body.slice("priority", "labels", "branch_name", "pr_url", "commit_sha")).to eq(
        "priority" => "high",
        "labels" => ["backend", "api"],
        "branch_name" => "codex/build-api",
        "pr_url" => "https://github.com/example/planner/pull/12",
        "commit_sha" => "abc1234def5678"
      )

      task = Task.last
      expect(task.priority).to eq("high")
      expect(task.labels).to eq(["backend", "api"])
      expect(task.branch_name).to eq("codex/build-api")
      expect(task.pr_url).to eq("https://github.com/example/planner/pull/12")
      expect(task.commit_sha).to eq("abc1234def5678")
    end

    it "updates task metadata" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      task = epic.tasks.create!(title: "Build API", status: "todo")

      patch project_epic_task_path(project, epic, task),
        params: {
          lock_version: task.lock_version,
          priority: "urgent",
          labels: ["release"],
          branch_name: "codex/release-api",
          pr_url: "https://github.com/example/planner/pull/21",
          commit_sha: "fedcba987654321"
        },
        as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.slice("priority", "labels", "branch_name", "pr_url", "commit_sha")).to eq(
        "priority" => "urgent",
        "labels" => ["release"],
        "branch_name" => "codex/release-api",
        "pr_url" => "https://github.com/example/planner/pull/21",
        "commit_sha" => "fedcba987654321"
      )
      task.reload
      expect(task.priority).to eq("urgent")
      expect(task.labels).to eq(["release"])
      expect(task.branch_name).to eq("codex/release-api")
      expect(task.pr_url).to eq("https://github.com/example/planner/pull/21")
      expect(task.commit_sha).to eq("fedcba987654321")
      expect(task.lock_version).to eq(1)
    end

    it "rejects invalid priority values" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")

      post project_epic_tasks_path(project, epic),
        params: { title: "Build API", status: "todo", priority: "p0" },
        as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Priority is not included in the list")
    end

    it "rejects non-array labels" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")

      post project_epic_tasks_path(project, epic),
        params: { title: "Build API", status: "todo", labels: "backend" },
        as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Labels #{Task::LABELS_FORMAT_ERROR}")
    end
  end

  describe "coordination safety" do
    it "rejects duplicate task titles within the same epic" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      epic.tasks.create!(title: "Build API", status: "todo")

      post project_epic_tasks_path(project, epic),
        params: { title: "  build api  ", status: "todo" },
        as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Title has already been taken")
    end

    it "allows the same task title in a different epic" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      other_epic = project.epics.create!(title: "Review", status: "planned")
      epic.tasks.create!(title: "Build API", status: "todo")

      post project_epic_tasks_path(project, other_epic),
        params: { title: "Build API", status: "todo" },
        as: :json

      expect(response).to have_http_status(:created)
    end

    it "requires lock_version on updates" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      task = epic.tasks.create!(title: "Build API", status: "todo")

      patch project_epic_task_path(project, epic, task),
        params: { status: "in_progress" },
        as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include(Task::LOCK_VERSION_REQUIRED_ERROR)
      expect(task.reload.status).to eq("todo")
    end

    it "rejects stale updates with a conflict response" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      task = epic.tasks.create!(title: "Build API", status: "todo")
      task.update!(status: "in_progress", lock_version: task.lock_version)

      patch project_epic_task_path(project, epic, task),
        params: { status: "done", lock_version: 0 },
        as: :json

      expect(response).to have_http_status(:conflict)
      expect(response.parsed_body.fetch("errors")).to include("Update conflict: record changed since it was loaded. Refresh and retry with the latest lock_version.")
      expect(task.reload.status).to eq("in_progress")
    end
  end

  describe "GET /projects/:project_id/epics/:epic_id/tasks" do
    it "filters tasks by status" do
      project = Project.create!(name: "Planner")
      epic = project.epics.create!(title: "Delivery", status: "planned")
      matching_task = epic.tasks.create!(title: "Build API", status: "todo")
      epic.tasks.create!(title: "Review API", status: "done")

      get project_epic_tasks_path(project, epic), params: { status: "todo" }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.pluck("id")).to eq([matching_task.id])
      expect(response.parsed_body.first.fetch("labels")).to eq([])
      expect(response.parsed_body.first.fetch("lock_version")).to eq(0)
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
