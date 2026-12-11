import { logger } from '@/utils/logger.js'
import { app } from './src/app.js'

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
