# ACME Salary Management

## Goal

Give ACME’s HR manager one place to maintain current salaries for 10,000 employees across multiple countries and answer basic compensation questions.

## Scope

- Search and browse employees by name or employee code. Filter by country and department.
- Add and edit employee records with a unique employee code, name, country, department, currency, and annual base salary.
- View employee count and minimum, average, and maximum annual base salary by country and currency. Filter the summary by department.
- Load 10,000 synthetic employee records into PostgreSQL. Provide automated Rails tests and deployment and demo instructions.

## Decisions

The first release tracks current annual base salary. History, effective dates, bonuses, approvals, and payroll processing require workflows outside current salary maintenance. Report each currency separately because conversion requires dated rates and an agreed reporting policy. Excel import and employee self-service are deferred to keep the first release focused on the HR workflow. A deployed assessment demo uses synthetic records behind private access. Real employee data requires individual accounts, permissions, and an audit trail.

## Acceptance criteria

HR can search for a seeded employee, update the salary, reload the page, and see the saved value. Invalid input shows field-level feedback and preserves the previous record. Summary figures update after a save and keep currencies separate. The test suite covers employee validation, search, pagination, salary updates, and salary aggregates. The submission includes incremental Git commits, a deployed demo, and a short walkthrough video.