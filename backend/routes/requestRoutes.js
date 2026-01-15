import express from 'express';
import { createRequest, deleteRequest, updateRequest, getRequest, setArrivalTime, getArrivalTime } from '../controllers/requestController.js';
import { authenticateToken } from '../middleware/authMiddleware.js';

const router = express.Router();

// GET /api/request/get - Získání dnešního requestu uživatele (vyžaduje token)
router.get('/get', authenticateToken, getRequest);

// POST /api/request/create - Vytvoření nového requestu (vyžaduje token)
router.post('/create', authenticateToken, createRequest);

// PUT /api/request/update - Úprava dnešního requestu uživatele (vyžaduje token)
router.put('/update', authenticateToken, updateRequest);

// DELETE /api/request/delete - Smazání dnešního requestu uživatele (vyžaduje token)
router.delete('/delete', authenticateToken, deleteRequest);

// POST /api/request/arrival-time - Nastavení času příchodu na sraz (vyžaduje token)
router.post('/arrival-time', authenticateToken, setArrivalTime);

// GET /api/request/arrival-time - Získání času příchodu na sraz (vyžaduje token)
router.get('/arrival-time', authenticateToken, getArrivalTime);

export default router;

