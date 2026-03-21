class CommentsController < ApplicationController
  before_action :set_project
  before_action :set_epic
  before_action :set_task
  before_action :set_comment, only: %i[show update destroy]

  def index
    render json: @task.comments.order(:created_at)
  end

  def show
    render json: @comment
  end

  def create
    comment = @task.comments.new(comment_params)

    if comment.save
      render json: comment, status: :created
    else
      render_validation_errors(comment)
    end
  end

  def update
    if @comment.update(comment_params)
      render json: @comment
    else
      render_validation_errors(@comment)
    end
  end

  def destroy
    @comment.destroy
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
    @task = @epic.tasks.find(params[:task_id])
  end

  def set_comment
    @comment = @task.comments.find(params[:id])
  end

  def comment_params
    return params.require(:comment).permit(:author, :body) if params[:comment].is_a?(ActionController::Parameters)

    ActionController::Parameters.new(params.slice(:author, :body).to_h).permit(:author, :body)
  end
end
