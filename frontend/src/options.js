export const countries = {
  IN: 'India',
  US: 'United States',
  GB: 'United Kingdom',
};

export const currencies = ['INR', 'USD', 'GBP'];
export const departments = ['Engineering', 'Finance', 'Operations', 'Sales'];

export function formatSalary(amount, currency) {
  return new Intl.NumberFormat(undefined, {
    style: 'currency',
    currency,
    currencyDisplay: 'code',
  }).format(amount);
}
