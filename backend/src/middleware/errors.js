export function notFound(req, res) { res.status(404).json({ message: 'The requested endpoint was not found.' }); }

export function errorHandler(error, req, res, next) {
  if (res.headersSent) return next(error);
  const status = Number(error.status) || (error.name === 'ValidationError' ? 400 : 500);
  const message = status >= 500 ? 'Something went wrong. Please try again.' : error.message;
  if (status >= 500) console.error(error);
  return res.status(status).json({ message });
}
