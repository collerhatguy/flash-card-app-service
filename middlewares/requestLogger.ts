import { pinoHttp } from 'pino-http'
import { randomUUID } from 'node:crypto'
import { logger } from '../utils/logger.js'

export const requestLogger = pinoHttp({
  logger,
  genReqId: (req, res) => {
    const id = randomUUID()
    res.setHeader('X-Request-Id', id)
    return id
  },
})
