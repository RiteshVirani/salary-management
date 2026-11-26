import { useEffect, useState } from 'react';
import { requestJson } from './api';
import EmployeeForm from './EmployeeForm';
import { countries, departments, formatSalary } from './options';

const emptyFilters = { q: '', country_code: '', department: '' };

export default function EmployeesPage() {
  const [filters, setFilters] = useState(emptyFilters);
  const [query, setQuery] = useState({ ...emptyFilters, page: 1 });
  const [result, setResult] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [editor, setEditor] = useState(null);
  const [notice, setNotice] = useState('');

  useEffect(() => {
    const controller = new AbortController();
    setLoading(true);
    setError('');

    const params = new URLSearchParams(query);
    requestJson(`/employees?${params}`, { signal: controller.signal })
      .then((data) => {
        if (!controller.signal.aborted) setResult(data);
      })
      .catch(() => {
        if (!controller.signal.aborted) setError('Unable to load employees. Please try again.');
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });

    return () => controller.abort();
  }, [query]);

  function updateFilter(event) {
    const { name, value } = event.target;
    setFilters((current) => ({ ...current, [name]: value }));
  }

  function applyFilters(event) {
    event.preventDefault();
    setQuery({ ...filters, page: 1 });
  }

  function refreshAfterSave(employee) {
    setEditor(null);
    setNotice(`Saved ${employee.full_name} (${employee.employee_code}).`);
    setQuery((current) => ({ ...current }));
  }

  const pagination = result?.pagination;

  return (
    <>
      <div className="page-title">
        <h1>Employees</h1>
        <button className="primary" disabled={Boolean(editor)} onClick={() => { setEditor({ employee: null }); setNotice(''); }}>
          Add employee
        </button>
      </div>
      {notice && <p className="notice" role="status">{notice}</p>}
      {editor && (
        <EmployeeForm
          key={editor.employee?.id ?? 'new'}
          employee={editor.employee}
          onSaved={refreshAfterSave}
          onCancel={() => setEditor(null)}
        />
      )}
      <section className="panel" aria-label="Employee directory">
        <form className="filters" onSubmit={applyFilters}>
          <label>Name or employee code
            <input name="q" type="search" value={filters.q} onChange={updateFilter} />
          </label>
          <label>Country
            <select name="country_code" value={filters.country_code} onChange={updateFilter}>
              <option value="">All countries</option>
              {Object.entries(countries).map(([code, name]) => <option key={code} value={code}>{name}</option>)}
            </select>
          </label>
          <label>Department
            <select name="department" value={filters.department} onChange={updateFilter}>
              <option value="">All departments</option>
              {departments.map((name) => <option key={name}>{name}</option>)}
            </select>
          </label>
          <button type="submit">Search</button>
        </form>

        {loading && <p role="status">Loading employees…</p>}
        {error && <p role="alert" className="error">{error}</p>}
        {!loading && !error && result?.employees.length === 0 && <p>No employees match your filters.</p>}

        {!loading && !error && result?.employees.length > 0 && (
          <>
            <div className="table-scroll">
              <table aria-label="Employees">
                <thead>
                  <tr>
                    <th scope="col">Employee code</th><th scope="col">Name</th>
                    <th scope="col">Country</th><th scope="col">Department</th>
                    <th scope="col" className="amount">Annual base salary</th><th scope="col">Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {result.employees.map((employee) => (
                    <tr key={employee.id}>
                      <td>{employee.employee_code}</td>
                      <td>{employee.full_name}</td>
                      <td>{countries[employee.country_code]}</td>
                      <td>{employee.department}</td>
                      <td className="amount">{formatSalary(employee.annual_salary, employee.currency)}</td>
                      <td>
                        <button
                          disabled={Boolean(editor)}
                          aria-label={`Edit ${employee.full_name} (${employee.employee_code})`}
                          onClick={() => { setEditor({ employee }); setNotice(''); }}
                        >
                          Edit
                        </button>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
            <div className="pagination">
              <span>Page {pagination.page} of {pagination.total_pages} · {pagination.total.toLocaleString()} employees</span>
              <div className="actions">
                <button disabled={pagination.page <= 1} onClick={() => setQuery({ ...query, page: pagination.page - 1 })}>
                  Previous
                </button>
                <button disabled={pagination.page >= pagination.total_pages} onClick={() => setQuery({ ...query, page: pagination.page + 1 })}>
                  Next
                </button>
              </div>
            </div>
          </>
        )}
      </section>
    </>
  );
}
