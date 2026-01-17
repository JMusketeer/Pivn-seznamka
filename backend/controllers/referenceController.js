import { prisma } from '../lib/prisma.js';
import { REQUEST_DEADLINE_HOUR, REQUEST_DEADLINE_MINUTE, PUB_VOTING_DEADLINE_HOUR, PUB_VOTING_DEADLINE_MINUTE } from '../systemVariables.js';

/**
 * Získá seznam všech genderů.
 * Veřejný endpoint (nevyžaduje autentizaci).
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const getGenders = async (req, res) => {
  try {
    // Získáme všechny gendery z databáze
    const genders = await prisma.gender.findMany({
      orderBy: {
        id: 'asc', // Seřadíme podle ID
      },
    });

    // Vrátíme seznam genderů
    res.status(200).json(genders);
  } catch (error) {
    console.error('Chyba při získávání genderů:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Získá seznam všech lokací.
 * Veřejný endpoint (nevyžaduje autentizaci).
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const getLocations = async (req, res) => {
  try {
    // Získáme všechny lokace z databáze
    const locations = await prisma.location.findMany({
      orderBy: {
        id: 'asc', // Seřadíme podle ID
      },
    });

    // Vrátíme seznam lokací
    res.status(200).json(locations);
  } catch (error) {
    console.error('Chyba při získávání lokací:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Získá seznam všech jazyků.
 * Veřejný endpoint (nevyžaduje autentizaci).
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const getLanguages = async (req, res) => {
  try {
    // Získáme všechny jazyky z databáze
    const languages = await prisma.language.findMany({
      orderBy: {
        id: 'asc', // Seřadíme podle ID
      },
    });

    // Vrátíme seznam jazyků
    res.status(200).json(languages);
  } catch (error) {
    console.error('Chyba při získávání jazyků:', error);
    
    // Kontrola, zda je problém s Prisma clientem
    if (error.message && error.message.includes('Cannot read properties of undefined')) {
      return res.status(500).json({ 
        error: 'Prisma client není správně vygenerován. Spusťte v backend složce: npm run prisma:generate' 
      });
    }
    
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Získá časový limit pro vytváření a mazání requestů.
 * Veřejný endpoint (nevyžaduje autentizaci).
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const getDeadline = async (req, res) => {
  try {
    const deadlineTime = `${REQUEST_DEADLINE_HOUR}:${REQUEST_DEADLINE_MINUTE.toString().padStart(2, '0')}`;
    
    res.status(200).json({
      hour: REQUEST_DEADLINE_HOUR,
      minute: REQUEST_DEADLINE_MINUTE,
      time: deadlineTime,
    });
  } catch (error) {
    console.error('Chyba při získávání deadline:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Získá časový limit pro hlasování o hospodě a přidávání hospod.
 * Veřejný endpoint (nevyžaduje autentizaci).
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const getPubVotingDeadline = async (req, res) => {
  try {
    const deadlineTime = `${PUB_VOTING_DEADLINE_HOUR}:${PUB_VOTING_DEADLINE_MINUTE.toString().padStart(2, '0')}`;
    
    res.status(200).json({
      hour: PUB_VOTING_DEADLINE_HOUR,
      minute: PUB_VOTING_DEADLINE_MINUTE,
      time: deadlineTime,
    });
  } catch (error) {
    console.error('Chyba při získávání deadline pro hlasování o hospodě:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};
