class SalarySummaryController < ApplicationController
  def index
	employees = Employee.all
	if params[:department].is_a?(String) && params[:department].present?
	  employees = employees.where(department: params[:department])
	end

	render json: { rows: SalarySummary.call(employees) }
  end
end
