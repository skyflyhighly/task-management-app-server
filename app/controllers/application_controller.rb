class ApplicationController < ActionController::API
  # Global error handling
  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
  rescue_from ActionController::ParameterMissing, with: :bad_request

  private

  def not_found(exception)
    render json: {
      error: "Not Found",
      message: exception.message,
      status: 404
    }, status: :not_found
  end

  def unprocessable_entity(exception)
    render json: {
      error: "Unprocessable Entity",
      message: exception.record.errors.full_messages,
      status: 422
    }, status: :unprocessable_entity
  end

  def bad_request(exception)
    render json: {
      error: "Bad Request",
      message: exception.message,
      status: 400
    }, status: :bad_request
  end
end
