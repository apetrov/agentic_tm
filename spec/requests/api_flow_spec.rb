require "rails_helper"

RSpec.describe "API flow" do
  describe "GET /AGENTS.md" do
    it "serves the agents documentation" do
      get "/AGENTS.md"

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/markdown")
      expect(response.body).to include("This file explains how agents should use the Agentic Task Manager API.")
      expect(response.body).to include("Base URL: `http://localhost:3333`")
      expect(response.body).not_to include("http://localhost:3000")
    end
  end

  describe "nested resources" do
    it "creates and traverses the hierarchy" do
      post projects_path,
        params: {
          name: "Planner",
          description: "Agent planning space",
          git_repo: "https://github.com/example/planner.git"
        },
        as: :json

      expect(response).to have_http_status(:created)
      project_id = response.parsed_body.fetch("id")
      expect(response.parsed_body.fetch("git_repo")).to eq("https://github.com/example/planner.git")

      post project_epics_path(project_id),
        params: { title: "Delivery", description: "Ship the API", status: "planned" },
        as: :json

      expect(response).to have_http_status(:created)
      epic_id = response.parsed_body.fetch("id")

      post project_epic_tasks_path(project_id, epic_id),
        params: {
          title: "Build tasks API",
          description: "CRUD for tasks",
          status: "todo",
          assignee: "builder-agent"
        },
        as: :json

      expect(response).to have_http_status(:created)
      task_id = response.parsed_body.fetch("id")

      post project_epic_task_comments_path(project_id, epic_id, task_id),
        params: { author: "review-agent", body: "Ready for validation." },
        as: :json

      expect(response).to have_http_status(:created)
      comment_id = response.parsed_body.fetch("id")

      get projects_path, as: :json
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.pluck("id")).to include(project_id)

      get lookup_projects_path, params: { git_repo: "https://github.com/example/planner.git" }
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.fetch("id")).to eq(project_id)

      get project_epics_path(project_id), as: :json
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.pluck("id")).to include(epic_id)

      get project_epic_tasks_path(project_id, epic_id), as: :json
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.pluck("id")).to include(task_id)

      get project_epic_task_comments_path(project_id, epic_id, task_id), as: :json
      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.pluck("id")).to include(comment_id)
    end
  end

  describe "validation failures" do
    it "returns validation errors for invalid data" do
      post projects_path, params: { description: "Missing name" }, as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Name can't be blank")
    end
  end
end
