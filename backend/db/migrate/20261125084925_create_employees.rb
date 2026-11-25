class CreateEmployees < ActiveRecord::Migration[7.1]
  def change
    create_table :employees do |t|
      t.string :employee_code, null: false, limit: 32
      t.string :full_name, null: false, limit: 120
      t.string :country_code, null: false, limit: 2
      t.string :department, null: false
      t.decimal :annual_salary, precision: 14, scale: 2, null: false
      t.string :currency, null: false, limit: 3

      t.timestamps
    end

    add_index :employees, :employee_code, unique: true
    add_check_constraint :employees,
      "annual_salary > 0 AND annual_salary <> 'NaN'::numeric",
      name: "employees_positive_salary"
  end
end
