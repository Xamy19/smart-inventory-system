export function getErrorMessage(error, fallback = 'Something went wrong. Please try again.') {
  const data = error?.response?.data;
  if (data?.errors && Array.isArray(data.errors) && data.errors.length > 0) {
    const details = data.errors
      .map((e) => (e.field ? `${e.field}: ${e.message}` : e.message))
      .join('; ');
    return data.message ? `${data.message} (${details})` : details;
  }
  if (data?.message) return data.message;
  if (error?.code === 'ERR_NETWORK') {
    return 'Cannot reach the API server. Make sure the Express backend is running.';
  }
  return error?.message || fallback;
}

export function getFieldErrors(error) {
  const errors = error?.response?.data?.errors;
  if (!Array.isArray(errors)) return {};
  return errors.reduce((acc, item) => {
    if (item.field) acc[item.field] = item.message;
    return acc;
  }, {});
}
