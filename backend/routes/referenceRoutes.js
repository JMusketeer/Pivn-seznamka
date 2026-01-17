import express from 'express';
import { getGenders, getLocations, getLanguages, getDeadline, getPubVotingDeadline } from '../controllers/referenceController.js';

const router = express.Router();

// GET /api/reference/genders - Získání seznamu genderů (veřejný endpoint)
router.get('/genders', getGenders);

// GET /api/reference/locations - Získání seznamu lokací (veřejný endpoint)
router.get('/locations', getLocations);

// GET /api/reference/languages - Získání seznamu jazyků (veřejný endpoint)
router.get('/languages', getLanguages);

// GET /api/reference/deadline - Získání časového limitu pro requesty (veřejný endpoint)
router.get('/deadline', getDeadline);

// GET /api/reference/pub-voting-deadline - Získání časového limitu pro hlasování o hospodě (veřejný endpoint)
router.get('/pub-voting-deadline', getPubVotingDeadline);

export default router;

