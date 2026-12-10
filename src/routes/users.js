import express from 'express';
export const usersRouter = express.Router();
usersRouter.get('/', (req, res, next) => {
    res.send('respond with a resource');
});
