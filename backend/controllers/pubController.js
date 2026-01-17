import { prisma } from '../lib/prisma.js';
import { PUB_VOTING_DEADLINE_HOUR, PUB_VOTING_DEADLINE_MINUTE } from '../systemVariables.js';

/** @author Zuzana Tomková <3 (s velikou pomocí) */

const MAX_PUB_NAME_LENGTH = 100;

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

    // 2.1. Normalizace názvu (odstranění přebytečných mezer)
    const normalizedName = name.trim().replace(/\s+/g, ' ');

    // 2.2. Validace maximální délky názvu
    if (normalizedName.length > MAX_PUB_NAME_LENGTH) {
      return res.status(400).json({ 
        error: `Název hospody nesmí být delší než ${MAX_PUB_NAME_LENGTH} znaků.` 
      });
    }

    // 3. Kontrola času - zda je před stanoveným časem pro přidávání hospod
    const now = new Date();
    const today = getPragueToday();
    const deadline = new Date(today);
    deadline.setHours(PUB_VOTING_DEADLINE_HOUR, PUB_VOTING_DEADLINE_MINUTE, 0, 0);

    if (now >= deadline) {
      const deadlineTime = `${PUB_VOTING_DEADLINE_HOUR}:${PUB_VOTING_DEADLINE_MINUTE.toString().padStart(2, '0')}`;
      return res.status(400).json({ 
        error: `Hospodu lze přidat pouze do ${deadlineTime}.` 
      });
    }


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

    // 5.5. Kontrola duplicitního názvu hospody ve skupině (case-insensitive)
    const existingPub = await prisma.pub.findFirst({
      where: {
        idGroup: idGroup,
        name: {
          equals: normalizedName,
          mode: 'insensitive', // Case-insensitive comparison (PostgreSQL)
        },
      },
    });

    if (existingPub) {
      return res.status(400).json({ 
        error: 'Hospoda s tímto názvem již existuje ve vaší skupině.' 
      });
    }

    // 6. Vytvoření pubu v databázi
    const newPub = await prisma.pub.create({
      data: {
        name: normalizedName,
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
    
    // Handle Prisma unique constraint violations
    if (error.code === 'P2002') {
      return res.status(400).json({ 
        error: 'Hospoda s tímto názvem již existuje.' 
      });
    }
    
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
      orderBy: [
        { votes: 'desc' }, // Nejdříve podle počtu hlasů (sestupně)
        { id: 'asc' },     // Pak podle ID (pro konzistenci)
      ],
    });

    // 5. Extrahujeme názvy a hlasy do samostatných polí
    const names = pubs.map(pub => pub.name);
    const votes = pubs.map(pub => pub.votes || 0);

    // 6. Vrátíme seznam pubů s dodatečnými informacemi
    res.status(200).json({
      pubs: pubs,
      count: pubs.length,
      names: names,
      votes: votes,
    });
  } catch (error) {
    console.error('Chyba při získávání hospod:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Přidá hlas pro hospodu v aktuální skupině uživatele.
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Middleware přidá req.user.email do requestu.
 * Hlasování je možné pouze do stanoveného času.
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const votePub = async (req, res) => {
  const { idPub } = req.body;
  const userEmail = req.user.email; // Email z middleware

  try {
    // 1. Validace povinných polí
    if (idPub === undefined || idPub === null) {
      return res.status(400).json({ error: 'ID hospody je vyžadováno.' });
    }

    // 2. Validace typu
    if (typeof idPub !== 'number' || !Number.isInteger(idPub)) {
      return res.status(400).json({ error: 'ID hospody musí být číslo.' });
    }

    // 2.1. Validace, že ID je kladné číslo
    if (idPub <= 0) {
      return res.status(400).json({ error: 'ID hospody musí být kladné číslo.' });
    }

    // 3. Kontrola času - zda je před stanoveným časem pro hlasování
    const now = new Date();
    const today = getPragueToday();
    const deadline = new Date(today);
    deadline.setHours(PUB_VOTING_DEADLINE_HOUR, PUB_VOTING_DEADLINE_MINUTE, 0, 0);

    if (now >= deadline) {
      const deadlineTime = `${PUB_VOTING_DEADLINE_HOUR}:${PUB_VOTING_DEADLINE_MINUTE.toString().padStart(2, '0')}`;
      return res.status(400).json({ 
        error: `Hlasování je možné pouze do ${deadlineTime}.` 
      });
    }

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

    // 5. Ověření existence hospody a že patří do skupiny uživatele
    const pub = await prisma.pub.findUnique({
      where: { id: idPub },
      include: {
        group: true,
      },
    });

    if (!pub) {
      return res.status(404).json({ 
        error: `Hospoda s ID ${idPub} neexistuje.` 
      });
    }

    if (pub.idGroup !== idGroup) {
      return res.status(400).json({ 
        error: 'Tato hospoda nepatří do vaší skupiny.' 
      });
    }

    // 6. Inkrementace hlasů (pokud votes je null, nastavíme na 1)
    const currentVotes = pub.votes || 0;
    const updatedPub = await prisma.pub.update({
      where: { id: idPub },
      data: {
        votes: currentVotes + 1,
      },
      include: {
        group: true,
      },
    });

    // 7. Vrátíme aktualizovaný pub
    res.status(200).json({
      message: 'Hlas byl úspěšně přidán.',
      pub: updatedPub,
    });
  } catch (error) {
    console.error('Chyba při hlasování:', error);
    
    // Handle Prisma errors
    if (error.code === 'P2025') {
      return res.status(404).json({ 
        error: 'Hospoda nenalezena.' 
      });
    }
    
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};
