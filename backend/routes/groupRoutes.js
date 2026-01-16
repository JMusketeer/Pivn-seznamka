import express from 'express';
import { getCurrentGroup, getGroupHistory, getGroupDetail, triggerMatching } from '../controllers/groupController.js';
import { authenticateToken } from '../middleware/authMiddleware.js';

const router = express.Router();

// Všechny routy vyžadují přihlášení
router.use(authenticateToken);

router.get('/current', getCurrentGroup);  // GET /group/current
router.get('/history', getGroupHistory);  // GET /group/history (odpovídá požadavku na historii)
router.get('/:id', getGroupDetail);       // GET /group/{id} (obsahuje i členy)

// Dočasný endpoint pro testování párování (v produkci by měl být chráněn admin rolí nebo spouštěn cronem)
router.post('/match', triggerMatching);

export default router;