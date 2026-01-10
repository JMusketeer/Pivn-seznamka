import express from 'express';
import { createRequest, deleteRequest, updateRequest, getRequest } from '../controllers/requestController.js';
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

export default router;

