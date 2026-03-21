require "test_helper"

class ProjectsControllerTest < ActionDispatch::IntegrationTest
  test "show returns project status with nested epics and tasks" do
    project = projects(:one)

    get project_path(project), as: :json

    assert_response :success

    body = response.parsed_body
    assert_equal project.id, body["id"]

    epics = body["epics"]
    assert_equal 1, epics.length
    assert_equal project.epics.first.id, epics.first["id"]

    tasks = epics.first["tasks"]
    assert_equal 1, tasks.length
    assert_equal project.epics.first.tasks.first.id, tasks.first["id"]
  end
end
