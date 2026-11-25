class EmployeesController < ApplicationController
  PAGE_SIZE = 25
  FIELDS = %i[id employee_code full_name country_code department annual_salary currency].freeze

  rescue_from ActiveRecord::RecordNotUnique do
    render json: { errors: { employee_code: ["has already been taken"] } }, status: 422
  end

  def index
	employees = Employee.all
	%i[country_code department].each do |field|
	  value = params[field]
	  employees = employees.where(field => value) if value.is_a?(String) && value.present?
	end

	if params[:q].is_a?(String) && params[:q].strip.present?
	  term = "%#{Employee.sanitize_sql_like(params[:q].strip)}%"
	  employees = employees.where("full_name ILIKE :term OR employee_code ILIKE :term", term: term)
	end

	total = employees.count
	total_pages = [(total + PAGE_SIZE - 1) / PAGE_SIZE, 1].max
	requested_page = Integer(params[:page].to_s, 10, exception: false) || 1
	page = requested_page.clamp(1, total_pages)
	rows = employees.order(:id).offset((page - 1) * PAGE_SIZE).limit(PAGE_SIZE)

	render json: {
	  employees: rows.map { |employee| employee_json(employee) },
	  pagination: { page: page, per_page: PAGE_SIZE, total: total, total_pages: total_pages }
	}
  end

  def create
    employee = Employee.new(employee_params)
    save(employee, status: :created)
  end

  def update
    employee = Employee.find(params[:id])
    employee.assign_attributes(employee_params)
    save(employee, status: :ok)
  end

  private

  def employee_params
	employee = params[:employee]
	unless employee.is_a?(ActionController::Parameters) && employee.present?
	  raise ActionController::ParameterMissing.new(:employee)
	end

	employee.permit(:employee_code, :full_name, :country_code, :department, :annual_salary, :currency)
  end

  def save(employee, status:)
    if employee.save
      render json: employee_json(employee), status: status
    else
      render json: { errors: employee.errors.to_hash }, status: 422
    end
  end

  def employee_json(employee)
    employee.as_json(only: FIELDS).merge("annual_salary" => employee.annual_salary.to_s("F"))
  end
end
