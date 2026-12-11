import express from 'express'
import cookieParser from 'cookie-parser'
import { errorHandler, notFound } from '@/middlewares/errorHandler.js'
import { requestLogger } from '@/middlewares/requestLogger.js'

export const app = express()
app.use(requestLogger)
app.use(express.json())
app.use(express.urlencoded({ extended: false }))
app.use(cookieParser())

app.use(notFound)
app.use(errorHandler)
