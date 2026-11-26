# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

random = Random.new(42)

locations = [
  {
    country: "IN", currency: "INR", salary_range: 450_000..3_600_000,
    first_names: %w[Deepak Rohan Neha Krishnan Priya Nikhil],
    last_names: %w[Shah Sharma Mehta Iyer Singh]
  },
  {
    country: "US", currency: "USD", salary_range: 50_000..190_000,
    first_names: %w[Alex Morgan Jamie Jordan Taylor],
    last_names: %w[Carter Chen Rivera Brooks Reed]
  },
  {
    country: "GB", currency: "GBP", salary_range: 28_000..135_000,
    first_names: %w[Sam Amelia Rowan Oliver Isla],
    last_names: %w[Clarke Jones Wilson Bell Green]
  }
].freeze

(1..10_000).each_slice(500) do |employee_numbers|
  rows = employee_numbers.map do |number|
    location = locations[(number - 1) % locations.length]
    first_name = location.fetch(:first_names).sample(random: random)
    last_name = location.fetch(:last_names).sample(random: random)
    annual_salary = random.rand(location.fetch(:salary_range))
    cents = random.rand(100)

    {
      employee_code: format("EMP-%05d", number),
      full_name: "#{first_name} #{last_name}",
      country_code: location.fetch(:country),
      department: Employee::DEPARTMENTS.sample(random: random),
      annual_salary: format("%d.%02d", annual_salary, cents),
      currency: location.fetch(:currency)
    }
  end

  Employee.insert_all(rows, unique_by: :employee_code)
end

puts "Processed 10,000 demo employee records."
