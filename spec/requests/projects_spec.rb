require "rails_helper"

RSpec.describe "Projects" do
  describe "POST /projects" do
    it "stores git_repo in canonical host/path form" do
      post projects_path,
        params: {
          name: "Planner",
          description: "Agent planning space",
          git_repo: "https://github.com/Example/Planner.git"
        },
        as: :json

      expect(response).to have_http_status(:created)
      expect(response.parsed_body.fetch("git_repo")).to eq("github.com/example/planner")
      expect(Project.last.git_repo).to eq("github.com/example/planner")
    end

    it "rejects malformed git_repo values" do
      post projects_path,
        params: {
          name: "Planner",
          git_repo: "github.com/example"
        },
        as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Git repo #{Project::GIT_REPO_FORMAT_ERROR}")
    end

    it "rejects duplicate git_repo values after normalization" do
      Project.create!(name: "Planner", git_repo: "github.com/example/planner")

      post projects_path,
        params: {
          name: "Duplicate",
          git_repo: "git@github.com:example/planner.git"
        },
        as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Git repo has already been taken")
    end
  end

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
      expect(body.fetch("git_repo")).to eq("github.com/example/planner")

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
    it "returns the project status for a matching HTTPS git repo" do
      project = Project.create!(
        name: "Planner",
        description: "Agent planning space",
        git_repo: "github.com/example/planner"
      )
      epic = project.epics.create!(title: "Delivery", description: "Ship the API", status: "planned")
      task = epic.tasks.create!(title: "Build tasks API", description: "CRUD for tasks", status: "todo")
      task.comments.create!(author: "review-agent", body: "Ready for validation.")

      get lookup_projects_path, params: { git_repo: "https://github.com/example/planner.git" }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.fetch("id")).to eq(project.id)
      expect(response.parsed_body.fetch("epics").length).to eq(1)
      expect(response.parsed_body.fetch("epics").first.fetch("tasks").length).to eq(1)
    end

    it "returns the project status for a matching SSH git repo" do
      project = Project.create!(
        name: "Planner",
        description: "Agent planning space",
        git_repo: "github.com/example/planner"
      )

      get lookup_projects_path, params: { git_repo: "git@github.com:example/planner.git" }

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.fetch("id")).to eq(project.id)
    end

    it "returns validation errors when git_repo is missing" do
      get lookup_projects_path

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Git repo can't be blank")
    end

    it "returns validation errors when git_repo is malformed" do
      get lookup_projects_path, params: { git_repo: "github.com/example" }

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include(Project::GIT_REPO_FORMAT_ERROR)
    end

    it "returns not found when no project matches the normalized git_repo" do
      Project.create!(name: "Planner", git_repo: "github.com/example/planner")

      get lookup_projects_path, params: { git_repo: "https://github.com/example/other.git" }

      expect(response).to have_http_status(404)
      expect(response.parsed_body.fetch("error")).to include("Couldn't find Project")
    end
  end

  describe "PATCH /projects/:id" do
    it "normalizes git_repo updates to canonical host/path form" do
      project = Project.create!(name: "Planner", git_repo: "github.com/example/planner")

      patch project_path(project),
        params: { git_repo: "git@github.com:Example/Renamed.git" },
        as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.fetch("git_repo")).to eq("github.com/example/renamed")
      expect(project.reload.git_repo).to eq("github.com/example/renamed")
    end

    it "rejects malformed git_repo updates" do
      project = Project.create!(name: "Planner", git_repo: "github.com/example/planner")

      patch project_path(project),
        params: { git_repo: "github.com/example" },
        as: :json

      expect(response).to have_http_status(422)
      expect(response.parsed_body.fetch("errors")).to include("Git repo #{Project::GIT_REPO_FORMAT_ERROR}")
      expect(project.reload.git_repo).to eq("github.com/example/planner")
    end
  end
end
