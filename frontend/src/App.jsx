import { useState } from 'react';
import EmployeesPage from './EmployeesPage';
import SalarySummaryPage from './SalarySummaryPage';

export default function App() {
  const [screen, setScreen] = useState('employees');

  return (
    <>
      <header>
        <div className="site-header">
          <strong>Salary Management</strong>
          <nav aria-label="Main navigation">
            <button aria-pressed={screen === 'employees'} onClick={() => setScreen('employees')}>
              Employees
            </button>
            <button aria-pressed={screen === 'summary'} onClick={() => setScreen('summary')}>
              Salary Summary
            </button>
          </nav>
        </div>
      </header>
      <main>
        {screen === 'employees' ? <EmployeesPage /> : <SalarySummaryPage />}
      </main>
    </>
  );
}
