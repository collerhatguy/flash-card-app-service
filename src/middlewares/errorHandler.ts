import type { ErrorRequestHandler, RequestHandler } from 'express'

export const notFound: RequestHandler = (req, res) => {
  res.status(404).json({ message: 'Not found', errorId: String(req.id) })
}

export const errorHandler: ErrorRequestHandler = (err, req, res, next) => {
  if (res.headersSent) return next(err)

  const errorId = String(req.id)
  const status =
    typeof err.status === 'number' && err.status >= 400 && err.status < 600
      ? err.status
      : 500

  // the full detail (including stack) goes to the logs only
  req.log.error({ err, errorId }, 'Request failed')

  res.status(status).json({
    // don't leak internals on 500s
    message: status >= 500 ? 'Something went wrong' : err.message,
    errorId,
  })
}
