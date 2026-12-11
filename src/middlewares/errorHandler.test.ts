import { describe, it, expect, jest } from '@jest/globals'
import type { NextFunction, Request, Response } from 'express'
import { errorHandler, notFound } from './errorHandler.js'

function setup(options: { id?: string | number; headersSent?: boolean } = {}) {
  const { id = 'req-123', headersSent = false } = options

  const req = { id, log: { error: jest.fn() } }
  const res = { headersSent, status: jest.fn(), json: jest.fn() }
  res.status.mockReturnValue(res) // res.status(...) returns res, so .json() can chain
  const next = jest.fn()

  return {
    req,
    res,
    next,
    // the same objects, typed so they can be passed to the middleware
    args: [req, res, next] as unknown as [Request, Response, NextFunction],
  }
}

function httpError(message: string, status: number) {
  return Object.assign(new Error(message), { status })
}

describe('notFound', () => {
  it('responds with 404, a message, and the request id as errorId', () => {
    const { res, args } = setup({ id: 'abc-123' })

    notFound(...args)

    expect(res.status).toHaveBeenCalledWith(404)
    expect(res.json).toHaveBeenCalledWith({
      message: 'Not found',
      errorId: 'abc-123',
    })
  })

  it('converts a non-string request id to a string', () => {
    const { res, args } = setup({ id: 42 })

    notFound(...args)

    expect(res.json).toHaveBeenCalledWith({
      message: 'Not found',
      errorId: '42',
    })
  })
})

describe('errorHandler', () => {
  describe('client errors (below 500)', () => {
    it.each([400, 401, 403, 404, 422, 499])(
      'uses status %i and exposes the error message',
      status => {
        const { res, args } = setup({ id: 'req-1' })

        errorHandler(httpError('Invalid input', status), ...args)

        expect(res.status).toHaveBeenCalledWith(status)
        expect(res.json).toHaveBeenCalledWith({
          message: 'Invalid input',
          errorId: 'req-1',
        })
      },
    )
  })

  describe('server errors (500 and above)', () => {
    it.each([500, 502, 503])(
      'uses status %i and hides the internal message',
      status => {
        const { res, args } = setup({ id: 'req-2' })

        errorHandler(
          httpError('password authentication failed for user admin', status),
          ...args,
        )

        expect(res.status).toHaveBeenCalledWith(status)
        // an exact match also proves nothing extra (such as the error text) leaks
        expect(res.json).toHaveBeenCalledWith({
          message: 'Something went wrong',
          errorId: 'req-2',
        })
      },
    )

    it('defaults to 500 when the error has no status', () => {
      const { res, args } = setup({ id: 'req-3' })

      errorHandler(new Error('database exploded'), ...args)

      expect(res.status).toHaveBeenCalledWith(500)
      expect(res.json).toHaveBeenCalledWith({
        message: 'Something went wrong',
        errorId: 'req-3',
      })
    })

    it('ignores a status that is not a number', () => {
      const { res, args } = setup()

      errorHandler(Object.assign(new Error('nope'), { status: '404' }), ...args)

      expect(res.status).toHaveBeenCalledWith(500)
    })

    it('handles thrown values that are not Error objects', () => {
      const { res, args } = setup({ id: 'req-4' })

      errorHandler('boom', ...args)

      expect(res.status).toHaveBeenCalledWith(500)
      expect(res.json).toHaveBeenCalledWith({
        message: 'Something went wrong',
        errorId: 'req-4',
      })
    })
  })

  describe('logging', () => {
    it('logs the full error together with the errorId', () => {
      const { req, args } = setup({ id: 'req-5' })
      const err = httpError('Invalid input', 400)

      errorHandler(err, ...args)

      expect(req.log.error).toHaveBeenCalledWith(
        { err, errorId: 'req-5' },
        'Request failed',
      )
    })
  })

  describe('when the response has already started', () => {
    it('passes the error to next and does not respond or log', () => {
      const { req, res, next, args } = setup({ headersSent: true })
      const err = new Error('too late')

      errorHandler(err, ...args)

      expect(next).toHaveBeenCalledWith(err)
      expect(res.status).not.toHaveBeenCalled()
      expect(res.json).not.toHaveBeenCalled()
      expect(req.log.error).not.toHaveBeenCalled()
    })
  })
})
