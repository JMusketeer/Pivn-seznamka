import { prisma } from '../lib/prisma.js';

/**
 * Vytvoří nový report (nahlášení uživatele).
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Middleware přidá req.user.email do requestu jako reporterUser.
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const createReport = async (req, res) => {
  const { reportedUser, idReportList } = req.body;
  const reporterUser = req.user.email; // Email z middleware

  try {
    // 1. Validace povinných polí
    if (reportedUser === undefined || reportedUser === null) {
      return res.status(400).json({ error: 'Email nahlášeného uživatele je vyžadován.' });
    }

    if (idReportList === undefined || idReportList === null) {
      return res.status(400).json({ error: 'Důvod nahlášení je vyžadován.' });
    }

    // 2. Validace typů
    if (typeof reportedUser !== 'string' || reportedUser.trim() === '') {
      return res.status(400).json({ error: 'Email nahlášeného uživatele nesmí být prázdný.' });
    }

    if (typeof idReportList !== 'number' || !Number.isInteger(idReportList)) {
      return res.status(400).json({ error: 'Důvod nahlášení musí být číslo.' });
    }

    // 3. Kontrola, zda uživatel nenahlásil sám sebe
    if (reportedUser === reporterUser) {
      return res.status(400).json({ error: 'Nemůžete nahlásit sami sebe.' });
    }

    // 4. Ověření existence nahlášeného uživatele
    const reportedUserExists = await prisma.user.findUnique({
      where: { email: reportedUser },
    });

    if (!reportedUserExists) {
      return res.status(400).json({ 
        error: `Uživatel s emailem ${reportedUser} neexistuje.` 
      });
    }

    // 5. Ověření existence důvodu nahlášení (ReportList)
    const reportListExists = await prisma.reportList.findUnique({
      where: { id: idReportList },
    });

    if (!reportListExists) {
      return res.status(400).json({ 
        error: `Důvod nahlášení s ID ${idReportList} neexistuje.` 
      });
    }

    // 6. Vytvoření reportu v databázi
    const newReport = await prisma.report.create({
      data: {
        reportedUser: reportedUser,
        reporterUser: reporterUser,
        idReportList: idReportList,
      },
      include: {
        reportList: true,
        reported: {
          select: {
            email: true,
            name: true,
            surname: true,
          },
        },
      },
    });

    // 7. Vrátíme vytvořený report
    res.status(201).json({
      message: 'Report byl úspěšně vytvořen.',
      report: newReport,
    });
  } catch (error) {
    console.error('Chyba při vytváření reportu:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Získá všechny reporty, které vytvořil aktuální uživatel.
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Middleware přidá req.user.email do requestu.
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const getMyReports = async (req, res) => {
  const reporterUser = req.user.email; // Email z middleware

  try {
    // 1. Najdeme všechny reporty vytvořené aktuálním uživatelem
    const reports = await prisma.report.findMany({
      where: {
        reporterUser: reporterUser,
      },
      include: {
        reportList: true,
        reported: {
          select: {
            email: true,
            name: true,
            surname: true,
          },
        },
      },
      orderBy: {
        id: 'desc', // Nejnovější první
      },
    });

    // 2. Vrátíme seznam reportů
    res.status(200).json({
      reports: reports,
      count: reports.length,
    });
  } catch (error) {
    console.error('Chyba při získávání reportů:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Získá seznam všech důvodů nahlášení (report list).
 * Veřejný endpoint (nevyžaduje autentizaci).
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const getReportList = async (req, res) => {
  try {
    // Získáme všechny důvody nahlášení z databáze
    const reportLists = await prisma.reportList.findMany({
      orderBy: {
        id: 'asc', // Seřadíme podle ID
      },
    });

    // Vrátíme seznam důvodů nahlášení
    res.status(200).json(reportLists);
  } catch (error) {
    console.error('Chyba při získávání důvodů nahlášení:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

