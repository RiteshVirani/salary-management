import { useEffect, useState } from 'react';
import { requestJson } from './api';
import { countries, departments, formatSalary } from './options';

export default function SalarySummaryPage() {
  const [department, setDepartment] = useState('');
  const [rows, setRows] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    const controller = new AbortController();
    const params = new URLSearchParams({ department });
    setLoading(true);
    setError('');

    requestJson(`/salary_summary?${params}`, { signal: controller.signal })
      .then((data) => {
        if (!controller.signal.aborted) setRows(data.rows);
      })
      .catch(() => {
        if (!controller.signal.aborted) setError('Unable to load the salary summary.');
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });

    return () => controller.abort();
  }, [department]);

  return (
    <>
      <h1>Salary Summary</h1>
      <section className="panel" aria-label="Annual salaries by country and currency">
        <div className="filters">
          <label>Department
            <select value={department} onChange={(event) => setDepartment(event.target.value)}>
              <option value="">All departments</option>
              {departments.map((name) => <option key={name}>{name}</option>)}
            </select>
          </label>
        </div>
        {loading && <p role="status">Loading salary summary…</p>}
        {error && <p role="alert" className="error">{error}</p>}
        {!loading && !error && rows.length === 0 && <p>No salaries to report.</p>}
        {!loading && !error && rows.length > 0 && (
          <div className="table-scroll">
            <table>
              <caption>Annual base salaries by country and currency</caption>
              <thead>
                <tr>
                  <th scope="col">Country</th><th scope="col">Currency</th>
                  <th scope="col" className="amount">Employees</th>
                  <th scope="col" className="amount">Minimum</th>
                  <th scope="col" className="amount">Average</th>
                  <th scope="col" className="amount">Maximum</th>
                </tr>
              </thead>
              <tbody>
                {rows.map((row) => (
                  <tr key={`${row.country_code}-${row.currency}`}>
                    <td>{countries[row.country_code]}</td>
                    <td>{row.currency}</td>
                    <td className="amount">{row.employee_count.toLocaleString()}</td>
                    <td className="amount">{formatSalary(row.minimum, row.currency)}</td>
                    <td className="amount">{formatSalary(row.average, row.currency)}</td>
                    <td className="amount">{formatSalary(row.maximum, row.currency)}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </section>
    </>
  );
}
