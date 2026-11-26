export async function requestJson(path, { method = 'GET', body, signal } = {}) {
  const response = await fetch(path, {
    method,
    signal,
    headers: { Accept: 'application/json', 'Content-Type': 'application/json' },
    body: body === undefined ? undefined : JSON.stringify(body),
  });

  const payload = await response.json().catch(() => null);
  if (!response.ok || payload === null) {
    const error = new Error('The request failed. Please try again.');
    error.fields = payload?.errors;
    throw error;
  }

  return payload;
}
