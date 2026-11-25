class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound do
    render json: { errors: { base: ["Employee not found"] } }, status: 404
  end

  rescue_from ActionController::ParameterMissing do
    render json: { errors: { base: ["Employee details are required"] } }, status: 400
  end
end
