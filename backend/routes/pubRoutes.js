import express from 'express';
import { addPub, getPubs, votePub, getMyVote, changeVote } from '../controllers/pubController.js';
import { authenticateToken } from '../middleware/authMiddleware.js';

const router = express.Router();

// POST /api/pub/add - Přidání nové hospody do aktuální skupiny uživatele (vyžaduje token)
router.post('/add', authenticateToken, addPub);

// GET /api/pub/get - Získání seznamu hospod pro aktuální skupinu uživatele (vyžaduje token)
router.get('/get', authenticateToken, getPubs);

// POST /api/pub/vote - Přidání hlasu pro hospodu v aktuální skupině uživatele (vyžaduje token)
router.post('/vote', authenticateToken, votePub);

// GET /api/pub/my-vote - Získání hlasu aktuálního uživatele v jeho skupině (vyžaduje token)
router.get('/my-vote', authenticateToken, getMyVote);

// PUT /api/pub/change-vote - Změna hlasu uživatele na jinou hospodu (vyžaduje token)
router.put('/change-vote', authenticateToken, changeVote);

export default router;
