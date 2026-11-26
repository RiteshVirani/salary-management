require "test_helper"

class SalarySummaryApiTest < ActionDispatch::IntegrationTest
  test "reports only the selected department and reflects saved changes" do
    attributes = {
      full_name: "Asha Shah", country_code: "IN", currency: "INR", annual_salary: "100.00"
    }
    employee = Employee.create!(**attributes, employee_code: "E-1", department: "Engineering")
    Employee.create!(**attributes, employee_code: "E-2", department: "Finance")

    patch "/employees/#{employee.id}", params: { employee: { annual_salary: "125.00" } }, as: :json
    assert_response :ok

    get "/salary_summary", params: { department: "Engineering" }
    assert_response :ok

    rows = response.parsed_body.fetch("rows")
    assert_equal 1, rows.size
    assert_equal 1, rows.first.fetch("employee_count")
    assert_equal BigDecimal("125.00"), BigDecimal(rows.first.fetch("average"))
  end
end
