require "test_helper"

class EmployeeTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end

  setup do
    @employee = Employee.new(
      employee_code: " emp-30000 ", full_name: " Asha Sinha ",
      country_code: "in", department: "Engineering",
      annual_salary: "75000.50", currency: "inr"
    )
  end

  test "normalizes inputs and saves a decimal salary" do
    @employee.save!
    @employee.reload

    assert_equal "EMP-30000", @employee.employee_code
    assert_equal "Asha Sinha", @employee.full_name
    assert_equal "IN", @employee.country_code
    assert_equal "INR", @employee.currency
    assert_equal BigDecimal("75000.50"), @employee.annual_salary
  end

  test "rejects invalid amounts before PostgreSQL can round them" do
    [nil, "", "0", "-1", "abc", "NaN", "Infinity", "1.001", "1000000000000"].each do |amount|
      @employee.annual_salary = amount

      assert_not @employee.valid?, "Expected #{amount.inspect} to be rejected"
      assert @employee.errors[:annual_salary].present?
    end
  end

  test "rejects duplicate employee codes" do
    @employee.save!
    duplicate = @employee.dup

    assert_not duplicate.valid?
    assert duplicate.errors.of_kind?(:employee_code, :taken)
  end

  test "rejects unsupported country, currency, and department" do
    @employee.assign_attributes(country_code: "ZZ", currency: "XXX", department: "Unknown")

    assert_not @employee.valid?
    %i[country_code currency department].each do |field|
      assert @employee.errors[field].present?
    end
  end
end
