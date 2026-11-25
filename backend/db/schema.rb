# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.1].define(version: 2026_11_25_084925) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "employees", force: :cascade do |t|
    t.string "employee_code", limit: 32, null: false
    t.string "full_name", limit: 120, null: false
    t.string "country_code", limit: 2, null: false
    t.string "department", null: false
    t.decimal "annual_salary", precision: 14, scale: 2, null: false
    t.string "currency", limit: 3, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_code"], name: "index_employees_on_employee_code", unique: true
    t.check_constraint "annual_salary > 0::numeric AND annual_salary <> 'NaN'::numeric", name: "employees_positive_salary"
  end

end
