class Api::HealthController < ApplicationController
  # GET /api/health
  # Health check endpoint for monitoring and load balancers
  def show
    render json: {
      status: "ok",
      timestamp: Time.current.iso8601,
      version: Rails.application.config.version || "1.0.0"
    }
  end
end
