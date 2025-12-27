import express from 'express';
import { register, verify } from '../controllers/authController.js';

const router = express.Router();

// POST /api/auth/register
router.post('/register', register);

// POST /api/auth/verify
router.post('/verify', verify);

export default router;