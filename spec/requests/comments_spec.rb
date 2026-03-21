require "rails_helper"

RSpec.describe "Comments" do
  describe "POST /projects/:project_id/epics/:epic_id/tasks/:task_id/comments" do
    around do |example|
      original_behavior = ActionController::Parameters.action_on_unpermitted_parameters
      ActionController::Parameters.action_on_unpermitted_parameters = :raise
      example.run
    ensure
      ActionController::Parameters.action_on_unpermitted_parameters = original_behavior
    end

    let!(:project) { Project.create!(name: "Planner") }
    let!(:epic) { project.epics.create!(title: "Delivery", status: "planned") }
    let!(:task) { epic.tasks.create!(title: "Build tasks API", status: "todo") }

    it "accepts wrapped JSON comment attributes without raising on route keys" do
      post project_epic_task_comments_path(project, epic, task),
        params: { author: "review-agent", body: "Ready for validation." },
        as: :json

      expect(response).to have_http_status(:created)
      expect(response.parsed_body.slice("author", "body")).to eq(
        "author" => "review-agent",
        "body" => "Ready for validation."
      )
    end

    it "accepts nested comment payloads" do
      post project_epic_task_comments_path(project, epic, task),
        params: { comment: { author: "review-agent", body: "Ready for validation." } },
        as: :json

      expect(response).to have_http_status(:created)
      expect(response.parsed_body.slice("author", "body")).to eq(
        "author" => "review-agent",
        "body" => "Ready for validation."
      )
    end
  end
end
