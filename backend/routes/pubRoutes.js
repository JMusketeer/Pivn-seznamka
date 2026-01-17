import express from 'express';
import { addPub, getPubs, votePub } from '../controllers/pubController.js';
import { authenticateToken } from '../middleware/authMiddleware.js';

const router = express.Router();

// POST /api/pub/add - Přidání nové hospody do aktuální skupiny uživatele (vyžaduje token)
router.post('/add', authenticateToken, addPub);

// GET /api/pub/get - Získání seznamu hospod pro aktuální skupinu uživatele (vyžaduje token)
router.get('/get', authenticateToken, getPubs);

// POST /api/pub/vote - Přidání hlasu pro hospodu v aktuální skupině uživatele (vyžaduje token)
router.post('/vote', authenticateToken, votePub);

export default router;
