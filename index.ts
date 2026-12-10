import express from 'express'
import cookieParser from 'cookie-parser'
import { usersRouter } from './src/routes/users.js'
import { errorHandler, notFound } from './src/middlewares/errorHandler.js'
import { requestLogger } from './src/middlewares/requestLogger.js'
import { logger } from './src/utils/logger.js'

const app = express()

app.use(requestLogger)
app.use(express.json())
app.use(express.urlencoded({ extended: false }))
app.use(cookieParser())

app.use('/users', usersRouter)

app.use(notFound)
app.use(errorHandler)

process.on('unhandledRejection', reason =>
  logger.error({ err: reason }, 'Unhandled rejection'),
)
process.on('uncaughtException', err => {
  logger.fatal({ err }, 'Uncaught exception')
  process.exit(1) // PM2 restarts the app
})

const PORT = process.env.PORT || 3000
app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`)
})
