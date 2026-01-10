import { prisma } from '../lib/prisma.js';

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

