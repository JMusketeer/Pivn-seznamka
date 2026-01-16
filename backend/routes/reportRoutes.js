import express from 'express';
import { createReport, getMyReports, getReportList, getUserReportWeight } from '../controllers/reportController.js';
import { authenticateToken } from '../middleware/authMiddleware.js';

const router = express.Router();

// POST /api/report/create - Vytvoření nového reportu (vyžaduje token)
router.post('/create', authenticateToken, createReport);

// GET /api/report/my-reports - Získání všech reportů vytvořených aktuálním uživatelem (vyžaduje token)
router.get('/my-reports', authenticateToken, getMyReports);

// GET /api/report/list - Získání seznamu všech důvodů nahlášení (veřejný endpoint)
router.get('/list', getReportList);

// POST /api/report/user-weight - Získání součtu vah všech reportů napsaných na daného uživatele (veřejný endpoint)
router.post('/user-weight', getUserReportWeight);

export default router;

