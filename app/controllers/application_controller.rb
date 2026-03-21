class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound, with: :render_not_found
  rescue_from ActiveRecord::StaleObjectError, with: :render_stale_object

  private

  def render_validation_errors(record)
    render json: { errors: record.errors.full_messages }, status: :unprocessable_entity
  end

  def render_not_found(error)
    render json: { error: error.message }, status: :not_found
  end

  def render_stale_object(_error)
    render json: { errors: ["Update conflict: record changed since it was loaded. Refresh and retry with the latest lock_version."] }, status: :conflict
  end
end
