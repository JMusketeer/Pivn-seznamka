import { prisma } from '../lib/prisma.js';

/**
 * Získá aktuálního přihlášeného uživatele.
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Middleware přidá req.user.email do requestu.
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const getCurrentUser = async (req, res) => {
  try {
    // Email uživatele je dostupný z middleware (req.user.email)
    const userEmail = req.user.email;

    // Najdeme uživatele v databázi včetně gender vztahu
    const user = await prisma.user.findUnique({
      where: { email: userEmail },
      include: {
        gender: true, // Zahrne gender data (join)
      },
    });

    // Pokud uživatel neexistuje (mělo by se to stát jen zřídka)
    if (!user) {
      return res.status(404).json({ error: 'Uživatel nenalezen.' });
    }

    // Vrátíme kompletní data uživatele
    res.status(200).json(user);
  } catch (error) {
    console.error('Chyba při získávání aktuálního uživatele:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Aktualizuje profil přihlášeného uživatele.
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Middleware přidá req.user.email do requestu.
 * 
 * @param {Object} req - Express request objekt
 * @param {Object} res - Express response objekt
 */
export const updateProfile = async (req, res) => {
  const { name, surname, faculty, field, semester, favBeer, idGender } = req.body;
  const userEmail = req.user.email; // Email z middleware

  try {
    // 1. Validace idGender - pokud je poskytnut, ověříme, že existuje v databázi
    if (idGender !== undefined && idGender !== null) {
      const genderExists = await prisma.gender.findUnique({
        where: { id: idGender },
      });

      if (!genderExists) {
        return res.status(400).json({ 
          error: `Neplatná data. Gender s ID ${idGender} neexistuje.` 
        });
      }
    }

    // 2. Validace délky stringů
    if (name && name.length > 100) {
      return res.status(400).json({ error: 'Jméno může mít maximálně 100 znaků.' });
    }

    if (surname && surname.length > 100) {
      return res.status(400).json({ error: 'Příjmení může mít maximálně 100 znaků.' });
    }

    // 3. Příprava dat pro aktualizaci (přidáme jen poskytnutá pole)
    const updateData = {};
    if (name !== undefined) updateData.name = name;
    if (surname !== undefined) updateData.surname = surname;
    if (faculty !== undefined) updateData.faculty = faculty;
    if (field !== undefined) updateData.field = field;
    if (semester !== undefined) updateData.semester = semester;
    if (favBeer !== undefined) updateData.favBeer = favBeer;
    if (idGender !== undefined) updateData.idGender = idGender;

    // 4. Aktualizace uživatele v databázi
    const updatedUser = await prisma.user.update({
      where: { email: userEmail },
      data: updateData,
      include: {
        gender: true, // Zahrne gender data (join)
      },
    });

    // 5. Vrátíme aktualizovaného uživatele
    res.status(200).json({
      message: 'Profil byl úspěšně aktualizován.',
      user: updatedUser,
    });
  } catch (error) {
    console.error('Chyba při aktualizaci profilu:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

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

