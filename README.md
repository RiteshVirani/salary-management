# Salary Management

Rails, React, and PostgreSQL app for managing current annual base salaries. See [requirements](docs/requirements.md) for scope and acceptance criteria.

## Local setup

Use Ruby 3.3 or 3.4, PostgreSQL 14+, and Node 22.12+. Start PostgreSQL before running these commands.

```bash
cd backend
bundle install
bin/rails db:create
bin/rails db:migrate
bin/rails db:seed
bin/rails server
```

In another terminal, from the repository root:

```bash
cd frontend
npm run build
npm run dev
```

Open the URL Vite prints.

## Backend tests

From the repository root.

```bash
( cd backend && bin/rails test )
```

## Demo
- curl requests:
-- employees index - ( curl --location 'localhost:3000/employees?country_code=IN&page=2' )
-- employees create - ( curl --location 'localhost:3000/employees' \
							--form 'employee[employee_code]="EMP-20003"' \
							--form 'employee[full_name]="Employee three"' \
							--form 'employee[country_code]="IN"' \
							--form 'employee[department]="Operations"' \
							--form 'employee[annual_salary]="150000"' \
							--form 'employee[currency]="USD"' )
-- salary_summary - ( curl --location 'localhost:3000/salary_summary?department=Engineering' )
- Search for `EMP-00001`, change the annual salary, then open Salary Summary.
- The seed script generates 10,000 synthetic employees. The summary keeps currencies separate.

See [implementation notes](docs/implementation-notes.md) for design decisions.
