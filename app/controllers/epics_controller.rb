class EpicsController < ApplicationController
  before_action :set_project
  before_action :set_epic, only: %i[show update destroy]

  def index
    render json: @project.epics.order(:created_at)
  end

  def show
    render json: @epic
  end

  def create
    epic = @project.epics.new(epic_params)

    if epic.save
      render json: epic, status: :created
    else
      render_validation_errors(epic)
    end
  end

  def update
    if @epic.update(epic_params)
      render json: @epic
    else
      render_validation_errors(@epic)
    end
  end

  def destroy
    @epic.destroy
    head :no_content
  end

  private

  def set_project
    @project = Project.find(params[:project_id])
  end

  def set_epic
    @epic = @project.epics.find(params[:id])
  end

  def epic_params
    params.permit(:title, :description, :status)
  end
end
