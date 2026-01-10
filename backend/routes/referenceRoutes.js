import express from 'express';
import { getGenders, getLocations, getDeadline } from '../controllers/referenceController.js';

const router = express.Router();

// GET /api/reference/genders - Získání seznamu genderů (veřejný endpoint)
router.get('/genders', getGenders);

// GET /api/reference/locations - Získání seznamu lokací (veřejný endpoint)
router.get('/locations', getLocations);

// GET /api/reference/deadline - Získání časového limitu pro requesty (veřejný endpoint)
router.get('/deadline', getDeadline);

export default router;

