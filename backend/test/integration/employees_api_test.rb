require "test_helper"

class EmployeesApiTest < ActionDispatch::IntegrationTest
  setup do
    @attributes = {
      employee_code: "EMP-001", full_name: "Employee One",
      country_code: "IN", department: "Engineering",
      annual_salary: "75000.50", currency: "INR"
    }
    @employee = Employee.create!(@attributes)
  end

  test "searches case-insensitively and combines country and department filters" do
    Employee.create!(@attributes.merge(employee_code: "EMP-002", department: "Finance"))
    Employee.create!(@attributes.merge(employee_code: "EMP-003", country_code: "GB"))

    get "/employees", params: { q: "Employee", country_code: "IN", department: "Engineering" }

    assert_response :ok
    assert_equal [@employee.id], response.parsed_body.fetch("employees").pluck("id")
  end

  test "search treats wildcard input as text" do
    get "/employees", params: { q: "%" }

    assert_response :ok
    assert_empty response.parsed_body.fetch("employees")
  end

  test "returns stable pages and the filtered total" do
    25.times do |index|
      Employee.create!(@attributes.merge(employee_code: "EXTRA-#{index}"))
    end

    get "/employees", params: { page: 1 }
    assert_response :ok
    first_page = response.parsed_body.fetch("employees").pluck("id")
    assert_equal 25, first_page.size

    get "/employees", params: { page: 2 }
    assert_response :ok
    body = response.parsed_body
    assert_equal 26, body.fetch("pagination").fetch("total")
    second_page = body.fetch("employees").pluck("id")
    assert_equal 1, second_page.size
    assert_empty first_page & second_page
  end

  test "creates an employee" do
    assert_difference("Employee.count", 1) do
      post "/employees", params: { employee: @attributes.merge(employee_code: "EMP-002") }, as: :json
    end

    assert_response :created
    assert_equal "EMP-002", response.parsed_body.fetch("employee_code")
    assert_equal BigDecimal("75000.50"), BigDecimal(response.parsed_body.fetch("annual_salary"))
  end

  test "rejects duplicate creates without inserting a row" do
    assert_no_difference("Employee.count") do
      post "/employees", params: { employee: @attributes }, as: :json
    end

    assert_response 422
    assert response.parsed_body.fetch("errors").key?("employee_code")
  end

  test "updates the current salary" do
    patch "/employees/#{@employee.id}", params: { employee: { annual_salary: "81000.25" } }, as: :json

    assert_response :ok
    assert_equal BigDecimal("81000.25"), @employee.reload.annual_salary
  end

  test "preserves the saved salary when an update fails" do
    patch "/employees/#{@employee.id}", params: { employee: { annual_salary: "-1" } }, as: :json

    assert_response 422
    assert response.parsed_body.fetch("errors").key?("annual_salary")
    assert_equal BigDecimal("75000.50"), @employee.reload.annual_salary
  end

  test "returns 404 for an unknown employee" do
    patch "/employees/0", params: { employee: { annual_salary: "100.00" } }, as: :json

    assert_response :not_found
  end
end
