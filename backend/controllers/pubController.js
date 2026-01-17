import { prisma } from '../lib/prisma.js';

/** @author Zuzana Tomková <3 (s velikou pomocí) */

const getPragueToday = () => {
  const now = new Date();
  const formatter = new Intl.DateTimeFormat('en-US', {
    timeZone: 'Europe/Prague',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit'
  });
  const parts = formatter.formatToParts(now);
  const year = parts.find(p => p.type === 'year').value;
  const month = parts.find(p => p.type === 'month').value;
  const day = parts.find(p => p.type === 'day').value;
  return new Date(`${year}-${month}-${day}T00:00:00.000Z`);
};

/**
 * Vytvoří nový pub (hospodu) pro aktuální skupinu uživatele.
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Middleware přidá req.user.email do requestu.
 * Uživatel musí být členem skupiny pro dnešní den.
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const addPub = async (req, res) => {
  const { name } = req.body;
  const userEmail = req.user.email; // Email z middleware

  try {
    // 1. Validace povinných polí
    if (name === undefined || name === null) {
      return res.status(400).json({ error: 'Název hospody je vyžadován.' });
    }

    // 2. Validace datového typu
    if (typeof name !== 'string' || name.trim() === '') {
      return res.status(400).json({ error: 'Název hospody nesmí být prázdný.' });
    }

    // 3. Získání aktuálního data
    const today = getPragueToday();

    // 4. Najdeme request uživatele pro dnešek a získáme ID skupiny
    const userRequest = await prisma.request.findFirst({
      where: {
        emailUser: userEmail,
        date: today,
      },
    });

    if (!userRequest || !userRequest.idGroup) {
      return res.status(404).json({ 
        error: 'Pro dnešní den nejste v žádné skupině.' 
      });
    }

    const idGroup = userRequest.idGroup;

    // 5. Ověření existence skupiny
    const groupExists = await prisma.group.findUnique({
      where: { id: idGroup },
    });

    if (!groupExists) {
      return res.status(400).json({ 
        error: `Skupina s ID ${idGroup} neexistuje.` 
      });
    }

    // 6. Vytvoření pubu v databázi
    const newPub = await prisma.pub.create({
      data: {
        name: name.trim(),
        idGroup: idGroup,
        votes: 0, // Počáteční počet hlasů je 0
      },
      include: {
        group: true,
      },
    });

    // 7. Vrátíme vytvořený pub
    res.status(201).json({
      message: 'Hospoda byla úspěšně přidána.',
      pub: newPub,
    });
  } catch (error) {
    console.error('Chyba při přidávání hospody:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Získá všechny puby (hospody) pro aktuální skupinu uživatele.
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Middleware přidá req.user.email do requestu.
 * Vrátí puby pro skupinu, ve které je uživatel pro dnešní den.
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const getPubs = async (req, res) => {
  const userEmail = req.user.email; // Email z middleware

  try {
    // 1. Získání aktuálního data
    const today = getPragueToday();

    // 2. Najdeme request uživatele pro dnešek a získáme ID skupiny
    const userRequest = await prisma.request.findFirst({
      where: {
        emailUser: userEmail,
        date: today,
      },
    });

    if (!userRequest || !userRequest.idGroup) {
      return res.status(404).json({ 
        error: 'Pro dnešní den nejste v žádné skupině.' 
      });
    }

    const idGroup = userRequest.idGroup;

    // 3. Ověření existence skupiny
    const groupExists = await prisma.group.findUnique({
      where: { id: idGroup },
    });

    if (!groupExists) {
      return res.status(400).json({ 
        error: `Skupina s ID ${idGroup} neexistuje.` 
      });
    }

    // 4. Získáme všechny puby pro danou skupinu
    const pubs = await prisma.pub.findMany({
      where: {
        idGroup: idGroup,
      },
      include: {
        group: true,
      },
      orderBy: {
        id: 'asc', // Seřadíme podle ID
      },
    });

    // 5. Vrátíme seznam pubů
    res.status(200).json({
      pubs: pubs,
      count: pubs.length,
    });
  } catch (error) {
    console.error('Chyba při získávání hospod:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};
