# Implementation notes

- Rails owns validation and PostgreSQL performs aggregation. React displays the API response and keeps salary input as a string until submission.
- List results use stable ID ordering and pages of 25 records. A substring search and offset pagination are easy to review at 10,000 rows. Measure with PostgreSQL query plans before adding specialized indexes or keyset pagination.
- The reporting unit is country plus currency. Currency is independent of country because an employee may be paid in another supported currency. PostgreSQL rounds report averages to cents.
- AI usage for this starter: ChatGPT was asked to implement the backend tests for the Rails APIs and models, build frontend scope with React with incremental commits. The implementation uses separate tests for validation, currency grouping, and request behavior. When extending the project, add the prompts you actually use and record what you changed and how you checked it.
