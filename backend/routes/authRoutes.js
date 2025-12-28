import express from 'express';
import { register, verify, logout } from '../controllers/authController.js';
import { authenticateToken } from '../middleware/authMiddleware.js';

const router = express.Router();

// POST /api/auth/register
router.post('/register', register);

// POST /api/auth/verify
router.post('/verify', verify);

// POST /api/auth/logout - Odhlášení (vyžaduje token)
router.post('/logout', authenticateToken, logout);

export default router;