import express from 'express'
export const usersRouter = express.Router()

usersRouter.get('/', (req, res, next) => {
  throw new Error('Test error')
  res.json({ message: 'Users route is working!' })
})
