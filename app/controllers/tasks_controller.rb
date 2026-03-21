class TasksController < ApplicationController
  before_action :set_project
  before_action :set_epic
  before_action :set_task, only: %i[show update destroy]

  def index
    tasks = filtered_tasks
    return if performed?

    render json: tasks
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
    if params[:lock_version].blank?
      render json: { errors: [Task::LOCK_VERSION_REQUIRED_ERROR] }, status: :unprocessable_entity
      return
    end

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
    permitted = params.permit(:title, :description, :status, :assignee, :due_on, :priority, :branch_name, :pr_url, :commit_sha, :lock_version, labels: [])
    permitted[:labels] = params[:labels] if params.key?(:labels)
    permitted
  end

  def filtered_tasks
    tasks = @epic.tasks.ordered

    if params[:status].present?
      unless Task::STATUSES.include?(params[:status])
        render json: { errors: [Task::STATUS_FILTER_ERROR] }, status: :unprocessable_entity
        return
      end

      tasks = tasks.with_status(params[:status])
    end

    tasks = tasks.with_assignee(params[:assignee]) if params[:assignee].present?

    if params[:updated_since].present?
      updated_since = Time.zone.iso8601(params[:updated_since])
      tasks = tasks.updated_since(updated_since)
    end

    tasks
  rescue ArgumentError
    render json: { errors: [Task::UPDATED_SINCE_FILTER_ERROR] }, status: :unprocessable_entity
  end
end
