class Employee < ApplicationRecord
  COUNTRIES = %w[IN US GB].freeze
  CURRENCIES = %w[INR USD GBP].freeze
  DEPARTMENTS = %w[Engineering Finance Operations Sales].freeze

  normalizes :employee_code, :country_code, :currency, with: ->(value) { value.strip.upcase }
  normalizes :full_name, :department, with: ->(value) { value.strip }

  validates :employee_code, presence: true, uniqueness: true, length: { maximum: 32 }
  validates :full_name, presence: true, length: { maximum: 120 }
  validates :country_code, inclusion: { in: COUNTRIES }
  validates :currency, inclusion: { in: CURRENCIES }
  validates :department, inclusion: { in: DEPARTMENTS }
  validate :annual_salary_is_valid

  private

  def annual_salary_is_valid
    raw_salary = annual_salary_before_type_cast
    amount = BigDecimal(raw_salary.to_s, exception: false)

    if !amount&.finite? || !amount.positive? || amount >= 1_000_000_000_000
      errors.add(:annual_salary, "must be positive and below one trillion")
    elsif amount != amount.round(2)
      errors.add(:annual_salary, "must have at most two decimal places")
    end
  end
end
