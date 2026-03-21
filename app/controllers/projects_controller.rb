class ProjectsController < ApplicationController
  before_action :set_project, only: %i[show update destroy]

  def index
    render json: Project.order(:created_at)
  end

  def show
    render json: @project.as_json(include: { epics: { include: { tasks: { include: :comments } } } })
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
    @project = Project.includes(epics: { tasks: :comments }).find(params[:id])
  end

  def project_params
    params.permit(:name, :description)
  end
end
