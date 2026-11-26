require "test_helper"

class SalarySummaryTest < ActiveSupport::TestCase
  test "groups by both country and currency and rounds average to cents" do
    create_employee("001", "IN", "INR", "100.00")
    create_employee("002", "IN", "INR", "200.01")
    create_employee("003", "IN", "USD", "50.00")
    create_employee("004", "US", "USD", "80.00")

    rows = SalarySummary.call.index_by { |row| row.values_at(:country_code, :currency) }
    assert_equal [%w[IN INR], %w[IN USD], %w[US USD]], rows.keys

    inr = rows.fetch(%w[IN INR])
    assert_equal 2, inr.fetch(:employee_count)
    assert_equal BigDecimal("100.00"), BigDecimal(inr.fetch(:minimum))
    assert_equal BigDecimal("150.01"), BigDecimal(inr.fetch(:average))
    assert_equal BigDecimal("200.01"), BigDecimal(inr.fetch(:maximum))
    assert_equal 1, rows.fetch(%w[IN USD]).fetch(:employee_count)
  end

  test "returns no rows when the scope is empty" do
    assert_empty SalarySummary.call(Employee.none)
  end

  private

  def create_employee(code, country, currency, salary)
    Employee.create!(
      employee_code: "TEST-#{code}", full_name: "Employee #{code}",
      country_code: country, department: "Engineering", annual_salary: salary, currency: currency
    )
  end
end
