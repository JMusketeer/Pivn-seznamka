import express from 'express';
import { register, verify, getCurrentUser, logout } from '../controllers/authController.js';
import { authenticateToken } from '../middleware/authMiddleware.js';

const router = express.Router();

// POST /api/auth/register
router.post('/register', register);

// POST /api/auth/verify
router.post('/verify', verify);

// GET /api/auth/me - Získání aktuálního uživatele (vyžaduje token)
router.get('/me', authenticateToken, getCurrentUser);

// POST /api/auth/logout - Odhlášení (vyžaduje token)
router.post('/logout', authenticateToken, logout);

export default router;