class TasksController < ApplicationController
  before_action :set_project
  before_action :set_epic
  before_action :set_task, only: %i[show update destroy]

  def index
    render json: @epic.tasks.order(:created_at)
  end

  def show
    render json: @task
  end

  def create
    task = @epic.tasks.new(task_params)

    if task.save
      render json: task, status: :created
    else
      render_validation_errors(task)
    end
  end

  def update
    if @task.update(task_params)
      render json: @task
    else
      render_validation_errors(@task)
    end
  end

  def destroy
    @task.destroy
    head :no_content
  end

  private

  def set_project
    @project = Project.find(params[:project_id])
  end

  def set_epic
    @epic = @project.epics.find(params[:epic_id])
  end

  def set_task
    @task = @epic.tasks.find(params[:id])
  end

  def task_params
    params.permit(:title, :description, :status, :assignee, :due_on)
  end
end
