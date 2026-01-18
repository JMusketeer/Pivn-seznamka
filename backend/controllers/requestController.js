import { prisma } from '../lib/prisma.js';
import { REQUEST_DEADLINE_HOUR, REQUEST_DEADLINE_MINUTE, ARRIVAL_TIME_WINDOW_HOURS, PUB_VOTING_DEADLINE_HOUR, PUB_VOTING_DEADLINE_MINUTE } from '../systemVariables.js';
import { getPragueToday } from '../utils/dateUtils.js';


/**
 * Validuje preferovaný jazyk - kontroluje, zda jazyk existuje v databázi.
 * @param {number} idPreferredLanguage - ID preferovaného jazyka
 * @returns {Promise<string|null>} - Error message nebo null pokud je validní
 */
const validatePreferredLanguage = async (idPreferredLanguage) => {
  if (idPreferredLanguage === undefined || idPreferredLanguage === null) {
    return null; // Null je validní hodnota
  }

  if (typeof idPreferredLanguage !== 'number' || !Number.isInteger(idPreferredLanguage)) {
    return 'Preferovaný jazyk musí být číslo.';
  }

  // Kontrola existence jazyka v databázi
  const language = await prisma.language.findUnique({
    where: { id: idPreferredLanguage },
  });

  if (!language) {
    return 'Neplatný preferovaný jazyk.';
  }

  return null;
};

/**
 * Vytvoří nový request uživatele.
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Middleware přidá req.user.email do requestu.
 * Uživatel může mít za den pouze jeden request a vytvořit ho pouze do stanoveného času.
 *
 * DŮLEŽITÉ - Volitelná pole:
 * - numOfPeople: může být číslo 1-3 nebo null/undefined (nepovinné)
 * - numOfBeers: může být číslo 1-3 nebo null/undefined (nepovinné)
 * - idLocation: může být validní ID lokace nebo null/undefined (nepovinné)
 * - idPreferredLanguage: může být validní ID jazyka nebo null/undefined (nepovinné)
 * - sameGender: POVINNÉ pole, musí být boolean (true/false)
 *
 * Příklad body requestu:
 * {
 *   "sameGender": false,
 *   "numOfPeople": 2,
 *   "numOfBeers": 3,
 *   "idLocation": 1,
 *   "idPreferredLanguage": 1
 * }
 *
 * Příklad s null hodnotami (žádné preference):
 * {
 *   "sameGender": false,
 *   "numOfPeople": null,
 *   "numOfBeers": null,
 *   "idLocation": null,
 *   "idPreferredLanguage": null
 * }
 *
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const createRequest = async (req, res) => {
  const { numOfPeople, numOfBeers, idLocation, sameGender, idPreferredLanguage } = req.body;
  const userEmail = req.user.email; // Email z middleware



  try {
    // 0. Nastavení aktuálního data (jen datum, bez času)
    const today = getPragueToday();
    // 1. Kontrola, zda uživatel už nemá request na dnešní den
    const existingRequest = await prisma.request.findFirst({
      where: {
        emailUser: userEmail,
        date: today,
      },
    });

    if (existingRequest) {
      const deadlineTime = `${REQUEST_DEADLINE_HOUR}:${REQUEST_DEADLINE_MINUTE.toString().padStart(2, '0')}`;
      return res.status(400).json({ 
        error: `Už máte request pro dnešní den. Můžete ho smazat nebo upravit do ${deadlineTime}.` 
      });
    }

    // 2. Kontrola času - zda je před stanoveným časem
    const now = new Date();
    const deadline = new Date();
    deadline.setHours(REQUEST_DEADLINE_HOUR, REQUEST_DEADLINE_MINUTE, 0, 0);

    if (now >= deadline) {
      return res.status(400).json({ 
        error: `Request lze vytvořit pouze do ${REQUEST_DEADLINE_HOUR}:${REQUEST_DEADLINE_MINUTE.toString().padStart(2, '0')}.` 
      });
    }
    // 1. Validace povinných polí
    if (sameGender === undefined || sameGender === null) {
      return res.status(400).json({ error: 'Preference stejného pohlaví je vyžadována.' });
    }

    // 2. Validace typů a hodnot
    if (numOfPeople !== undefined && numOfPeople !== null) {
      if (typeof numOfPeople !== 'number' || !Number.isInteger(numOfPeople) || ![1, 2, 3].includes(numOfPeople)) {
        return res.status(400).json({ error: 'Počet lidí musí být hodnota 1, 2 nebo 3.' });
      }
    }

    if (numOfBeers !== undefined && numOfBeers !== null) {
      if (typeof numOfBeers !== 'number' || !Number.isInteger(numOfBeers) || ![1, 2, 3].includes(numOfBeers)) {
        return res.status(400).json({ error: 'Počet piv musí být hodnota 1, 2 nebo 3.' });
      }
    }

    if (idLocation !== undefined && idLocation !== null) {
      if (typeof idLocation !== 'number') {
        return res.status(400).json({ error: 'ID lokace musí být číslo.' });
      }
    }

    if (typeof sameGender !== 'boolean') {
      return res.status(400).json({ error: 'Preference stejného pohlaví musí být boolean hodnota.' });
    }

    const preferredLanguageError = await validatePreferredLanguage(idPreferredLanguage);
    if (preferredLanguageError) {
      return res.status(400).json({ error: preferredLanguageError });
    }

    // 2.1. Pokud sameGender je true, ověříme, že uživatel má idGender 1, 2 nebo 3
    if (sameGender === true) {
      const user = await prisma.user.findUnique({
        where: { email: userEmail },
        select: { idGender: true },
      });

      if (!user || !user.idGender || ![1, 2, 3].includes(user.idGender)) {
        return res.status(400).json({ 
          error: 'Preference stejného pohlaví je dostupná pouze pro uživatele, kteří uvedli své pohlaví.' 
        });
      }
    }

    // 3. Ověření existence lokace (pouze pokud je idLocation poskytnuta)
    if (idLocation !== undefined && idLocation !== null) {
      const locationExists = await prisma.location.findUnique({
        where: { id: idLocation },
      });

      if (!locationExists) {
        return res.status(400).json({
          error: `Neplatná data. Lokace s ID ${idLocation} neexistuje.`
        });
      }
    }

    // 4. Vytvoření requestu v databázi (ID se vygeneruje automaticky)
    const newRequest = await prisma.request.create({
      data: {
        numOfPeople: numOfPeople,
        numOfBeers: numOfBeers,
        idLocation: idLocation,
        sameGender: sameGender,
        idPreferredLanguage: idPreferredLanguage,
        emailUser: userEmail,
        date: today,
        idGroup: null, // Bude přiřazeno později při párování
      },
      include: {
        location: true,
      },
    });

    // 6. Vrátíme vytvořený request
    res.status(201).json({
      message: 'Request byl úspěšně vytvořen.',
      request: newRequest,
    });
  } catch (error) {
    console.error('Chyba při vytváření requestu:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Získá request uživatele pro dnešní den.
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Middleware přidá req.user.email do requestu.
 * Vrátí request uživatele pro dnešní den (pokud existuje).
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const getRequest = async (req, res) => {
  const userEmail = req.user.email; // Email z middleware

  try {
    // 1. Nastavení aktuálního data (jen datum, bez času)
    const today = getPragueToday();

    // 2. Najdeme request uživatele pro dnešní den
    const request = await prisma.request.findFirst({
      where: {
        emailUser: userEmail,
        date: today,
      },
      include: {
        location: true,
      },
    });

    // 3. Pokud request neexistuje, vrátíme null
    if (!request) {
      return res.status(200).json({
        request: null,
      });
    }

    // 4. Vrátíme request
    res.status(200).json({
      request: request,
    });
  } catch (error) {
    console.error('Chyba při získávání requestu:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Smaže request uživatele pro dnešní den.
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Middleware přidá req.user.email do requestu.
 * Najde a smaže request uživatele pro dnešní den (pokud existuje).
 * Mazání je možné pouze do stanoveného času.
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const deleteRequest = async (req, res) => {
  const userEmail = req.user.email; // Email z middleware

  try {
    // 1. Kontrola času - zda je před stanoveným časem
    const now = new Date();
    const deadline = new Date();
    deadline.setHours(REQUEST_DEADLINE_HOUR, REQUEST_DEADLINE_MINUTE, 0, 0);

    if (now >= deadline) {
      return res.status(400).json({ 
        error: `Request lze smazat pouze do ${REQUEST_DEADLINE_HOUR}:${REQUEST_DEADLINE_MINUTE.toString().padStart(2, '0')}.` 
      });
    }

    // 2. Nastavení aktuálního data (jen datum, bez času)
    const today = getPragueToday();

    // 3. Najdeme request uživatele pro dnešní den
    const request = await prisma.request.findFirst({
      where: {
        emailUser: userEmail,
        date: today,
      },
    });

    // 4. Ověříme, že request existuje
    if (!request) {
      return res.status(404).json({ error: 'Pro dnešní den nemáte žádný request.' });
    }

    // 5. Smazání requestu
    await prisma.request.delete({
      where: { id: request.id },
    });

    // 6. Vrátíme úspěšnou odpověď
    res.status(200).json({
      message: 'Request byl úspěšně smazán.',
    });
  } catch (error) {
    console.error('Chyba při mazání requestu:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Upraví request uživatele pro dnešní den.
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Middleware přidá req.user.email do requestu.
 * Úprava je možná pouze do stanoveného času.
 *
 * DŮLEŽITÉ - Rozlišení mezi undefined a null:
 * - Pokud pole není přítomné v body requestu (undefined): hodnota zůstane beze změny
 * - Pokud pole je přítomné s hodnotou null: hodnota se nastaví na null (vynulluje)
 * - Pokud pole je přítomné s validní hodnotou: hodnota se aktualizuje
 *
 * Příklad:
 * Body: { "numOfPeople": 2 } → změní pouze numOfPeople, ostatní pole zůstanou
 * Body: { "idLocation": null } → vynulluje idLocation
 * Body: { "numOfPeople": 2, "idLocation": null } → změní numOfPeople a vynulluje idLocation
 *
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const updateRequest = async (req, res) => {
  const { numOfPeople, numOfBeers, idLocation, sameGender, idPreferredLanguage } = req.body;
  const userEmail = req.user.email; // Email z middleware

  try {
    // 1. Kontrola času - zda je před stanoveným časem
    const now = new Date();
    const deadline = new Date();
    deadline.setHours(REQUEST_DEADLINE_HOUR, REQUEST_DEADLINE_MINUTE, 0, 0);

    if (now >= deadline) {
      const deadlineTime = `${REQUEST_DEADLINE_HOUR}:${REQUEST_DEADLINE_MINUTE.toString().padStart(2, '0')}`;
      return res.status(400).json({ 
        error: `Request lze upravit pouze do ${deadlineTime}.` 
      });
    }

    // 2. Nastavení aktuálního data (jen datum, bez času)
    const today = getPragueToday();

    // 3. Najdeme request uživatele pro dnešní den
    const existingRequest = await prisma.request.findFirst({
      where: {
        emailUser: userEmail,
        date: today,
      },
    });

    if (!existingRequest) {
      return res.status(404).json({ error: 'Pro dnešní den nemáte žádný request.' });
    }

    // 4. Validace vstupních dat
    // Rozlišujeme mezi:
    // - undefined (pole není v requestu) = ponechat stávající hodnotu
    // - null (pole je v requestu s hodnotou null) = vynullovat
    // - validní hodnota = aktualizovat
    const updateData = {};

    // numOfPeople - může být číslo 1-3 nebo null
    if (numOfPeople !== undefined) {
      if (numOfPeople === null) {
        updateData.numOfPeople = null;
      } else {
        if (typeof numOfPeople !== 'number' || !Number.isInteger(numOfPeople) || ![1, 2, 3].includes(numOfPeople)) {
          return res.status(400).json({ error: 'Počet lidí musí být hodnota 1, 2, 3 nebo null.' });
        }
        updateData.numOfPeople = numOfPeople;
      }
    }

    // numOfBeers - může být číslo 1-3 nebo null
    if (numOfBeers !== undefined) {
      if (numOfBeers === null) {
        updateData.numOfBeers = null;
      } else {
        if (typeof numOfBeers !== 'number' || !Number.isInteger(numOfBeers) || ![1, 2, 3].includes(numOfBeers)) {
          return res.status(400).json({ error: 'Počet piv musí být hodnota 1, 2, 3 nebo null.' });
        }
        updateData.numOfBeers = numOfBeers;
      }
    }

    // idLocation - může být číslo (validní ID lokace) nebo null
    if (idLocation !== undefined) {
      if (idLocation === null) {
        updateData.idLocation = null;
      } else {
        if (typeof idLocation !== 'number') {
          return res.status(400).json({ error: 'ID lokace musí být číslo nebo null.' });
        }

        // Ověření existence lokace
        const locationExists = await prisma.location.findUnique({
          where: { id: idLocation },
        });

        if (!locationExists) {
          return res.status(400).json({
            error: `Neplatná data. Lokace s ID ${idLocation} neexistuje.`
          });
        }
        updateData.idLocation = idLocation;
      }
    }

    // sameGender - může být pouze boolean (povinné pole, nelze vynullovat)
    if (sameGender !== undefined) {
      if (sameGender === null) {
        return res.status(400).json({ error: 'Preference stejného pohlaví nemůže být null.' });
      }

      if (typeof sameGender !== 'boolean') {
        return res.status(400).json({ error: 'Preference stejného pohlaví musí být boolean hodnota.' });
      }

      // Pokud sameGender je true, ověříme, že uživatel má idGender 1, 2 nebo 3
      if (sameGender === true) {
        const user = await prisma.user.findUnique({
          where: { email: userEmail },
          select: { idGender: true },
        });

        if (!user || !user.idGender || ![1, 2, 3].includes(user.idGender)) {
          return res.status(400).json({
            error: 'Preference stejného pohlaví je dostupná pouze pro uživatele, kteří uvedli své pohlaví.'
          });
        }
      }
      updateData.sameGender = sameGender;
    }

    // idPreferredLanguage - může být číslo (validní ID jazyka) nebo null
    if (idPreferredLanguage !== undefined) {
      if (idPreferredLanguage === null) {
        updateData.idPreferredLanguage = null;
      } else {
        const preferredLanguageError = await validatePreferredLanguage(idPreferredLanguage);
        if (preferredLanguageError) {
          return res.status(400).json({ error: preferredLanguageError });
        }
        updateData.idPreferredLanguage = idPreferredLanguage;
      }
    }

    // 5. Pokud nejsou žádná data k aktualizaci
    if (Object.keys(updateData).length === 0) {
      return res.status(400).json({ error: 'Nebyly poskytnuty žádné údaje k aktualizaci.' });
    }

    // 6. Aktualizace requestu
    const updatedRequest = await prisma.request.update({
      where: { id: existingRequest.id },
      data: updateData,
      include: {
        location: true,
      },
    });

    // 7. Vrátíme aktualizovaný request
    res.status(200).json({
      message: 'Request byl úspěšně aktualizován.',
      request: updatedRequest,
    });
  } catch (error) {
    console.error('Chyba při úpravě requestu:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Nastaví nebo aktualizuje čas příchodu uživatele na sraz.
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Uživatel musí být přiřazen do skupiny (idGroup musí být nastaven).
 * Čas příchodu lze zapsat pouze v časovém okně (od deadline do deadline + 2 hodiny).
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const setArrivalTime = async (req, res) => {
  const { arrivalTime } = req.body;
  const userEmail = req.user.email; // Email z middleware

  try {
    // 1. Nastavení aktuálního data (jen datum, bez času)
    const today = getPragueToday();

    // 2. Najdeme request uživatele pro dnešní den
    const existingRequest = await prisma.request.findFirst({
      where: {
        emailUser: userEmail,
        date: today,
      },
    });

    if (!existingRequest) {
      return res.status(404).json({ error: 'Pro dnešní den nemáte žádný request.' });
    }

    // 3. Kontrola, zda je uživatel přiřazen do skupiny
    if (!existingRequest.idGroup) {
      return res.status(400).json({ 
        error: 'Čas příchodu lze zapsat pouze po přiřazení do skupiny.' 
      });
    }

    // 4. Validace arrivalTime (očekáváme čas ve formátu "HH:mm" nebo "HH:mm:ss")
    if (arrivalTime === undefined || arrivalTime === null) {
      return res.status(400).json({ error: 'Čas příchodu je vyžadován.' });
    }

    // Parsování času (očekáváme formát "HH:mm" nebo "HH:mm:ss")
    const timePattern = /^([0-1]?[0-9]|2[0-3]):([0-5][0-9])(:([0-5][0-9]))?$/;
    if (typeof arrivalTime !== 'string' || !timePattern.test(arrivalTime)) {
      return res.status(400).json({ error: 'Neplatný formát času příchodu. Očekává se formát HH:mm nebo HH:mm:ss.' });
    }

    const [hours, minutes] = arrivalTime.split(':').map(Number);
    if (hours === undefined || minutes === undefined || hours < 0 || hours > 23 || minutes < 0 || minutes > 59) {
      return res.status(400).json({ error: 'Neplatný čas příchodu.' });
    }

    // Vytvoření DateTime s dnešním datem a zadaným časem pro validaci
    const arrivalDateTime = new Date(today);
    arrivalDateTime.setHours(hours, minutes, 0, 0);

    // 5. Kontrola časového okna (od konce hlasování hospody do konce hlasování + 2 hodiny)
    const votingDeadline = new Date(today);
    votingDeadline.setHours(PUB_VOTING_DEADLINE_HOUR, PUB_VOTING_DEADLINE_MINUTE, 0, 0);
    
    const windowEnd = new Date(votingDeadline);
    windowEnd.setHours(votingDeadline.getHours() + ARRIVAL_TIME_WINDOW_HOURS);

    // Kontrola, zda je arrivalTime v časovém okně (od konce hlasování hospody do konce hlasování + 2 hodiny)
    if (arrivalDateTime < votingDeadline || arrivalDateTime > windowEnd) {
      const deadlineTime = `${PUB_VOTING_DEADLINE_HOUR}:${PUB_VOTING_DEADLINE_MINUTE.toString().padStart(2, '0')}`;
      const windowEndHours = votingDeadline.getHours() + ARRIVAL_TIME_WINDOW_HOURS;
      const windowEndTime = `${windowEndHours}:${PUB_VOTING_DEADLINE_MINUTE.toString().padStart(2, '0')}`;
      return res.status(400).json({ 
        error: `Čas příchodu musí být v časovém okně od ${deadlineTime} do ${windowEndTime}.` 
      });
    }

    // 7. Aktualizace requestu s časem příchodu (Prisma uloží jen čas díky @db.Time)
    const updatedRequest = await prisma.request.update({
      where: { id: existingRequest.id },
      data: {
        arrivalTime: arrivalDateTime,
      },
      include: {
        location: true,
        group: true,
      },
    });

    // 8. Vrátíme aktualizovaný request
    res.status(200).json({
      message: 'Čas příchodu byl úspěšně nastaven.',
      request: updatedRequest,
    });
  } catch (error) {
    console.error('Chyba při nastavení času příchodu:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Získá čas příchodu uživatele na sraz.
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Vrátí čas příchodu uživatele pro dnešní den (pokud existuje a je nastaven).
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const getArrivalTime = async (req, res) => {
  const userEmail = req.user.email; // Email z middleware

  try {
    // 1. Nastavení aktuálního data (jen datum, bez času)
    const today = getPragueToday();

    // 2. Najdeme request přihlášeného uživatele pro dnešní den, abychom zjistili jeho skupinu
    const myRequest = await prisma.request.findFirst({
      where: {
        emailUser: userEmail,
        date: today,
      },
      select: {
        id: true,
        idGroup: true, // Potřebujeme znát ID skupiny
      },
    });

    // 3. Validace: Pokud request neexistuje nebo uživatel není ve skupině
    if (!myRequest) {
      return res.status(404).json({ error: 'Pro dnešní den nemáte žádný request.' });
    }

    if (!myRequest.idGroup) {
      return res.status(400).json({ 
        error: 'Nejste ještě přiřazeni do skupiny.' 
      });
    }

    // 4. Najdeme všechny requesty ve stejné skupině pro dnešní den
    const groupRequests = await prisma.request.findMany({
      where: {
        idGroup: myRequest.idGroup, // Filtrujeme podle ID skupiny, kterou jsme zjistili výše
        date: today,
      },
      select: {
        emailUser: true,   // Je dobré vrátit i email, abyste věděli, čí je který čas
        arrivalTime: true,
      },
    });

    // 5. Formátování časů pro všechny členy skupiny
    const formattedArrivals = groupRequests.map((req) => {
      let timeFormatted = null;

      if (req.arrivalTime) {
        const time = new Date(req.arrivalTime);
        const hours = time.getHours().toString().padStart(2, '0');
        const minutes = time.getMinutes().toString().padStart(2, '0');
        timeFormatted = `${hours}:${minutes}`;
      }

      return {
        email: req.emailUser,
        arrivalTime: timeFormatted,
        isMe: req.emailUser === userEmail // Volitelné: flag pro frontend, aby poznal, který čas je můj
      };
    });

    // 6. Vrátíme pole časů
    res.status(200).json({
      groupArrivals: formattedArrivals,
    });

  } catch (error) {
    console.error('Chyba při získávání času příchodu:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};
