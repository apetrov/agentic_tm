require "test_helper"

class ApiFlowTest < ActionDispatch::IntegrationTest
  test "agents documentation is served" do
    get "/AGENTS.md"

    assert_response :success
    assert_includes response.media_type, "text/markdown"
    assert_includes response.body, "This file explains how agents should use the Agentic Task Manager API."
  end

  test "agents can create and traverse the nested hierarchy" do
    post projects_path, params: { name: "Planner", description: "Agent planning space" }, as: :json
    assert_response :created
    project_id = response.parsed_body["id"]

    post project_epics_path(project_id),
      params: { title: "Delivery", description: "Ship the API", status: "planned" },
      as: :json
    assert_response :created
    epic_id = response.parsed_body["id"]

    post project_epic_tasks_path(project_id, epic_id),
      params: { title: "Build tasks API", description: "CRUD for tasks", status: "todo", assignee: "builder-agent" },
      as: :json
    assert_response :created
    task_id = response.parsed_body["id"]

    post project_epic_task_comments_path(project_id, epic_id, task_id),
      params: { author: "review-agent", body: "Ready for validation." },
      as: :json
    assert_response :created
    comment_id = response.parsed_body["id"]

    get projects_path, as: :json
    assert_response :success
    assert_includes response.parsed_body.map { |project| project["id"] }, project_id

    get project_epics_path(project_id), as: :json
    assert_response :success
    assert_includes response.parsed_body.map { |epic| epic["id"] }, epic_id

    get project_epic_tasks_path(project_id, epic_id), as: :json
    assert_response :success
    assert_includes response.parsed_body.map { |task| task["id"] }, task_id

    get project_epic_task_comments_path(project_id, epic_id, task_id), as: :json
    assert_response :success
    assert_includes response.parsed_body.map { |comment| comment["id"] }, comment_id
  end

  test "invalid data returns validation errors" do
    post projects_path, params: { description: "Missing name" }, as: :json

    assert_response :unprocessable_entity
    assert_includes response.parsed_body["errors"], "Name can't be blank"
  end
end
