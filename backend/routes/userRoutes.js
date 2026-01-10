import express from 'express';
import { getCurrentUser, updateProfile } from '../controllers/userController.js';
import { authenticateToken } from '../middleware/authMiddleware.js';

const router = express.Router();

// GET /api/user/me - Získání aktuálního uživatele (vyžaduje token)
router.get('/me', authenticateToken, getCurrentUser);

// PUT /api/user/profile - Vytvoření/aktualizace profilu (vyžaduje token)
router.put('/profile', authenticateToken, updateProfile);

export default router;

