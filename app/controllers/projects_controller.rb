class ProjectsController < ApplicationController
  before_action :set_project, only: %i[show update destroy]

  def index
    render json: Project.order(:created_at)
  end

  def lookup
    if params[:git_repo].blank?
      render json: { errors: ["Git repo can't be blank"] }, status: :unprocessable_entity
      return
    end

    normalized_git_repo = Project.normalize_git_repo(params[:git_repo])
    if normalized_git_repo.blank?
      render json: { errors: [Project::GIT_REPO_FORMAT_ERROR] }, status: :unprocessable_entity
      return
    end

    project = Project.with_full_status.find_by!(git_repo: normalized_git_repo)

    render json: project_status(project)
  end

  def show
    render json: project_status(@project)
  end

  def create
    project = Project.new(project_params)

    if project.save
      render json: project, status: :created
    else
      render_validation_errors(project)
    end
  end

  def update
    if @project.update(project_params)
      render json: @project
    else
      render_validation_errors(@project)
    end
  end

  def destroy
    @project.destroy
    head :no_content
  end

  private

  def set_project
    @project = Project.with_full_status.find(params[:id])
  end

  def project_params
    params.permit(:name, :description, :git_repo)
  end

  def project_status(project)
    project.as_json(include: { epics: { include: { tasks: { include: :comments } } } })
  end
end
