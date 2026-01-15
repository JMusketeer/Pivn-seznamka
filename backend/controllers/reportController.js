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
  const { reportedUser, idReportList, idGroup } = req.body;
  const reporterUser = req.user.email; // Email z middleware

  try {
    // 1. Validace povinných polí
    if (reportedUser === undefined || reportedUser === null) {
      return res.status(400).json({ error: 'Email nahlášeného uživatele je vyžadován.' });
    }

    if (idReportList === undefined || idReportList === null) {
      return res.status(400).json({ error: 'Důvod nahlášení je vyžadován.' });
    }

    if (idGroup === undefined || idGroup === null) {
      return res.status(400).json({ error: 'ID skupiny je vyžadováno.' });
    }

    // 2. Validace typů
    if (typeof reportedUser !== 'string' || reportedUser.trim() === '') {
      return res.status(400).json({ error: 'Email nahlášeného uživatele nesmí být prázdný.' });
    }

    if (typeof idReportList !== 'number' || !Number.isInteger(idReportList)) {
      return res.status(400).json({ error: 'Důvod nahlášení musí být číslo.' });
    }

    if (typeof idGroup !== 'number' || !Number.isInteger(idGroup)) {
      return res.status(400).json({ error: 'ID skupiny musí být číslo.' });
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

    // 6. Ověření existence skupiny
    const groupExists = await prisma.group.findUnique({
      where: { id: idGroup },
    });

    if (!groupExists) {
      return res.status(400).json({ 
        error: `Skupina s ID ${idGroup} neexistuje.` 
      });
    }

    // 7. Ověření, že oba uživatelé jsou ve stejné skupině
    const reporterRequest = await prisma.request.findFirst({
      where: {
        emailUser: reporterUser,
        idGroup: idGroup,
      },
    });

    const reportedRequest = await prisma.request.findFirst({
      where: {
        emailUser: reportedUser,
        idGroup: idGroup,
      },
    });

    if (!reporterRequest) {
      return res.status(400).json({ 
        error: 'Nejste členem této skupiny.' 
      });
    }

    if (!reportedRequest) {
      return res.status(400).json({ 
        error: 'Nahlášený uživatel není členem této skupiny.' 
      });
    }

    // 8. Kontrola omezení: v rámci jedné skupiny může uživatel nahlásit druhého uživatele za každý důvod pouze jednou
    const existingReport = await prisma.report.findFirst({
      where: {
        reporterUser: reporterUser,
        reportedUser: reportedUser,
        idGroup: idGroup,
        idReportList: idReportList,
      },
    });

    if (existingReport) {
      return res.status(400).json({ 
        error: 'Tento uživatel už byl v této skupině nahlášen za tento důvod.' 
      });
    }

    // 9. Vytvoření reportu v databázi
    const newReport = await prisma.report.create({
      data: {
        reportedUser: reportedUser,
        reporterUser: reporterUser,
        idReportList: idReportList,
        idGroup: idGroup,
      },
      include: {
        reportList: true,
        group: true,
      },
    });

    // 10. Vrátíme vytvořený report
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
        group: true,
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

/**
 * Získá součet vah všech reportů napsaných na daného uživatele.
 * Veřejný endpoint (nevyžaduje autentizaci).
 *
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const getUserReportWeight = async (req, res) => {
  const { email } = req.body;

  try {
    // 1. Validace parametru
    if (!email) {
      return res.status(400).json({ error: 'Email uživatele je vyžadován.' });
    }

    // 2. Ověření existence uživatele
    const userExists = await prisma.user.findUnique({
      where: { email: email },
    });

    if (!userExists) {
      return res.status(404).json({ 
        error: `Uživatel s emailem ${email} neexistuje.` 
      });
    }

    // 3. Najdeme všechny reporty napsané na daného uživatele
    const reports = await prisma.report.findMany({
      where: {
        reportedUser: email,
      },
      include: {
        reportList: true,
      },
    });

    // 4. Sečteme váhy všech reportů
    let totalWeight = 0;
    const weightByReason = {};

    reports.forEach((report) => {
      if (report.reportList && report.reportList.weight !== null && report.reportList.weight !== undefined) {
        const weight = report.reportList.weight;
        totalWeight += weight;

        // Seskupíme podle důvodu nahlášení
        const reasonId = report.idReportList;
        const reasonName = report.reportList.name || `Důvod ${reasonId}`;
        
        if (!weightByReason[reasonId]) {
          weightByReason[reasonId] = {
            id: reasonId,
            name: reasonName,
            weight: 0,
            count: 0,
          };
        }
        weightByReason[reasonId].weight += weight;
        weightByReason[reasonId].count += 1;
      }
    });

    // 5. Vrátíme součet vah a detailní rozpis
    res.status(200).json({
      email: email,
      totalWeight: totalWeight,
      totalReports: reports.length,
      weightByReason: Object.values(weightByReason),
    });
  } catch (error) {
    console.error('Chyba při získávání váhy reportů:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

