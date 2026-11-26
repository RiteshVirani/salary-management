import { useState } from 'react';
import { requestJson } from './api';
import { countries, currencies, departments } from './options';

const defaults = {
  employee_code: '',
  full_name: '',
  country_code: 'IN',
  department: 'Engineering',
  annual_salary: '',
  currency: 'INR',
};

const fields = [
  { name: 'employee_code', label: 'Employee code', maxLength: 32 },
  { name: 'full_name', label: 'Full name', maxLength: 120 },
  { name: 'country_code', label: 'Country', options: Object.entries(countries) },
  { name: 'department', label: 'Department', options: departments.map((value) => [value, value]) },
  { name: 'annual_salary', label: 'Annual base salary', inputMode: 'decimal' },
  { name: 'currency', label: 'Currency', options: currencies.map((value) => [value, value]) },
];

export default function EmployeeForm({ employee, onSaved, onCancel }) {
  const [form, setForm] = useState(() => {
    if (!employee) return { ...defaults };
    return Object.fromEntries(fields.map(({ name }) => [name, employee[name]]));
  });
  const [saving, setSaving] = useState(false);
  const [errors, setErrors] = useState({});

  function updateField(event) {
    const { name, value } = event.target;
    setForm((current) => ({ ...current, [name]: value }));
  }

  async function handleSubmit(event) {
    event.preventDefault();
    setSaving(true);
    setErrors({});

    try {
      const path = employee ? `/employees/${employee.id}` : '/employees';
      const saved = await requestJson(path, {
        method: employee ? 'PATCH' : 'POST',
        body: { employee: form },
      });
      onSaved(saved);
    } catch (error) {
      setErrors(error.fields ?? { base: ['Unable to save. Please try again.'] });
    } finally {
      setSaving(false);
    }
  }

  return (
    <section className="panel" aria-labelledby="employee-form-heading">
      <h2 id="employee-form-heading">{employee ? `Edit ${employee.full_name}` : 'Add employee'}</h2>
      <form onSubmit={handleSubmit}>
        {errors.base && <p className="error" role="alert">{errors.base.join(' ')}</p>}
        <fieldset disabled={saving}>
          <div className="form-fields">
            {fields.map(({ name, label, options, ...inputProps }) => {
              const fieldError = errors[name]?.join(' ');
              const props = {
                id: name, name, value: form[name], onChange: updateField,
                'aria-invalid': Boolean(fieldError),
                'aria-describedby': fieldError ? `${name}-error` : undefined,
              };
              return (
                <div className="field" key={name}>
                  <label htmlFor={name}>{label}</label>
                  {options ? (
                    <select {...props}>
                      {options.map(([value, text]) => <option key={value} value={value}>{text}</option>)}
                    </select>
                  ) : <input required {...props} {...inputProps} />}
                  {fieldError && <span id={`${name}-error`} className="error" role="alert">{fieldError}</span>}
                </div>
              );
            })}
          </div>
          <div className="actions">
            <button type="submit" className="primary">{saving ? 'Saving…' : 'Save employee'}</button>
            <button type="button" onClick={onCancel}>Cancel</button>
          </div>
        </fieldset>
      </form>
    </section>
  );
}
