import express from 'express';
import { getGenders, getLocations } from '../controllers/referenceController.js';

const router = express.Router();

// GET /api/reference/genders - Získání seznamu genderů (veřejný endpoint)
router.get('/genders', getGenders);

// GET /api/reference/locations - Získání seznamu lokací (veřejný endpoint)
router.get('/locations', getLocations);

export default router;

