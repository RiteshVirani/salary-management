class SalarySummary
  def self.call(employees = Employee.all)
    employees
      .group(:country_code, :currency)
      .order(:country_code, :currency)
      .pluck(
        :country_code,
        :currency,
        Arel.sql("COUNT(*)"),
        Arel.sql("MIN(annual_salary)"),
        Arel.sql("ROUND(AVG(annual_salary), 2)"),
        Arel.sql("MAX(annual_salary)")
      )
      .map do |country_code, currency, count, minimum, average, maximum|
        {
          country_code: country_code,
          currency: currency,
          employee_count: count.to_i,
          minimum: BigDecimal(minimum.to_s).to_s("F"),
          average: BigDecimal(average.to_s).to_s("F"),
          maximum: BigDecimal(maximum.to_s).to_s("F")
        }
      end
  end
end
