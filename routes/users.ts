import express from 'express'
export const usersRouter = express.Router()

usersRouter.get('/', (req, res, next) => {
  res.json({ message: 'Users route is working!' })
})
