import { prisma } from '../lib/prisma.js';
import { runMatching } from '../services/matchingService.js';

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
 * Získá aktuální skupinu přihlášeného uživatele pro dnešní den.
 */
export const getCurrentGroup = async (req, res) => {
  const userEmail = req.user.email;
  const today = getPragueToday();

  try {
    // 1. Najdeme request uživatele pro dnešek
    const request = await prisma.request.findFirst({
      where: { emailUser: userEmail, date: today },
    });

    if (!request || !request.idGroup) {
      return res.status(404).json({ message: 'Pro dnešní den nejste v žádné skupině.' });
    }

    // 2. Načteme detaily skupiny
    const group = await prisma.group.findUnique({
      where: { id: request.idGroup },
      include: {
        location: true,
        pubs: true, // Hospody navržené ve skupině
        requests: {
          include: {
            user: {
              select: {
                name: true,
                surname: true,
                faculty: true,
                favBeer: true,
                email: true, // Pro identifikaci (např. avatar)
                idGender: true
              }
            }
          }
        }
      }
    });

    res.status(200).json(group);
  } catch (error) {
    console.error('Chyba při získávání skupiny:', error);
    res.status(500).json({ error: 'Interní chyba serveru.' });
  }
};

/**
 * Získá historii skupin uživatele.
 */
export const getGroupHistory = async (req, res) => {
  const userEmail = req.user.email;
  const today = getPragueToday();

  try {
    // Najdeme všechny requesty uživatele, které mají přiřazenou skupinu a jsou starší než dnes
    const requests = await prisma.request.findMany({
      where: {
        emailUser: userEmail,
        idGroup: { not: null },
        date: { lt: today }
      },
      orderBy: { date: 'desc' },
      include: {
        group: {
          include: {
            location: true,
            requests: { // Členové té skupiny
              include: {
                user: {
                  select: { name: true, surname: true }
                }
              }
            }
          }
        }
      }
    });

    // Transformace dat pro frontend
    const history = requests.map(req => ({
      date: req.date,
      location: req.group.location.name,
      groupMembersCount: req.group.requests.length,
      members: req.group.requests.map(r => `${r.user.name} ${r.user.surname}`),
      idGroup: req.idGroup
    }));

    res.status(200).json(history);
  } catch (error) {
    console.error('Chyba historie:', error);
    res.status(500).json({ error: 'Interní chyba serveru.' });
  }
};

/**
 * Detail konkrétní skupiny (podle ID).
 */
export const getGroupDetail = async (req, res) => {
  const { id } = req.params;
  const groupId = parseInt(id);

  try {
    const group = await prisma.group.findUnique({
      where: { id: groupId },
      include: {
        location: true,
        requests: {
          include: {
            user: true
          }
        }
      }
    });

    if (!group) return res.status(404).json({ error: 'Skupina nenalezena.' });

    res.status(200).json(group);
  } catch (error) {
    res.status(500).json({ error: 'Interní chyba serveru.' });
  }
};

/**
 * ADMIN/DEV: Ruční spuštění párování.
 */
export const triggerMatching = async (req, res) => {
  try {
    await runMatching();
    res.status(200).json({ message: 'Párování dokončeno.' });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: 'Chyba při párování.' });
  }
};