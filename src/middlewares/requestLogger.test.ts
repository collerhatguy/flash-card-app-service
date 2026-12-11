import { describe, it, expect } from '@jest/globals'
import express from 'express'
import request from 'supertest'
import { requestLogger } from './requestLogger.js'

const UUID_V4 =
  /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/

function buildApp() {
  const app = express()
  app.use(requestLogger)

  app.get('/ping', (req, res) => {
    res.json({
      id: req.id,
      hasLogger: typeof req.log.info === 'function',
    })
  })

  return app
}

describe('requestLogger', () => {
  it('sets an X-Request-Id response header containing a UUID', async () => {
    const res = await request(buildApp()).get('/ping')

    expect(res.status).toBe(200)
    expect(res.headers['x-request-id']).toMatch(UUID_V4)
  })

  it('exposes the same id to handlers as req.id', async () => {
    const res = await request(buildApp()).get('/ping')

    expect(res.body.id).toBe(res.headers['x-request-id'])
  })

  it('generates a different id for every request', async () => {
    const app = buildApp()

    const responses = await Promise.all(
      Array.from({ length: 20 }, () => request(app).get('/ping')),
    )
    const ids = responses.map(r => r.headers['x-request-id'])

    expect(new Set(ids).size).toBe(20)
  })

  it('ignores a request id supplied by the client', async () => {
    const res = await request(buildApp())
      .get('/ping')
      .set('X-Request-Id', 'attacker-chosen-id')

    expect(res.headers['x-request-id']).not.toBe('attacker-chosen-id')
    expect(res.headers['x-request-id']).toMatch(UUID_V4)
    expect(res.body.id).not.toBe('attacker-chosen-id')
  })

  it('sets the header even when no route matches', async () => {
    const res = await request(buildApp()).get('/does-not-exist')

    expect(res.status).toBe(404)
    expect(res.headers['x-request-id']).toMatch(UUID_V4)
  })

  it('attaches a logger to the request', async () => {
    const res = await request(buildApp()).get('/ping')

    expect(res.body.hasLogger).toBe(true)
  })
})
