import { prisma } from '../lib/prisma.js'; // Použijeme sdílenou instanci
import { sendVerificationCode } from '../services/emailService.js'; // Importujeme naši novou službu
import crypto from 'crypto'; // Importujeme modul pro bezpečné generování

import jwt from 'jsonwebtoken'; // Pro práci s JWT
const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

/**
 * Zpracuje žádost o registraci / přihlášení.
 * Vygeneruje unikátní kód, uloží ho do databáze a "pošle" ho uživateli.
 */
export const register = async (req, res) => {
  const { email } = req.body;

  // 1. Základní validace
  if (!email || !EMAIL_REGEX.test(email)) {
    return res.status(400).json({ error: 'Je vyžadován platný e-mail.' });
  }

  try {
    // 2. Bezpečné generování kódu pomocí modulu crypto
    const code = crypto.randomInt(100000, 1000000).toString(); // Generuje číslo mezi 100000 a 999999
    const expiresAt = new Date(Date.now() + 10 * 60 * 1000); // Platnost 10 minut

    // 3. Vytvoření/nalezení uživatele a následné vytvoření/aktualizace přihlašovacího kódu.
    // Nejprve zajistíme, že uživatel existuje, aby byla splněna podmínka cizího klíče.
    await prisma.user.upsert({
      where: { email: email.toLowerCase() },
      update: {}, // Pokud uživatel existuje, nic s ním neděláme
      create: { email: email.toLowerCase() }, // Pokud neexistuje, vytvoříme ho jen s e-mailem
    });

    // Nyní můžeme bezpečně vytvořit/aktualizovat login kód, protože víme, že uživatel existuje.
    await prisma.loginCode.upsert({
      where: { email: email.toLowerCase() }, // Ukládáme e-mail malými písmeny pro konzistenci
      update: { code, expiresAt, used: false }, // Při aktualizaci resetujeme příznak 'used'
      create: { email: email.toLowerCase(), code, expiresAt, used: false },
    });

    // 4. Odeslání kódu pomocí naší nové e-mailové služby
    await sendVerificationCode(email, code);

    res.status(200).json({
      message: 'Ověřovací kód byl odeslán na váš e-mail.',
    });
  } catch (error) {
    console.error('Chyba při registraci:', error);
    // Pokud selže odeslání e-mailu, pošleme specifickou chybu
    if (error.message === 'Nepodařilo se odeslat ověřovací e-mail.') {
      return res.status(502).json({ error: 'Služba pro odesílání e-mailů selhala.' });
    }
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Ověří přihlašovací kód a přihlásí uživatele.
 */
export const verify = async (req, res) => {
  const { email, code } = req.body;

  // 1. Základní validace
  if (!email || !code) {
    return res.status(400).json({ error: 'E-mail a kód jsou vyžadovány.' });
  }

  if (typeof code !== 'string' || code.length !== 6 || !/^\d{6}$/.test(code)) {
    return res.status(400).json({ error: 'Kód musí být 6místné číslo.' });
  }

  try {
    const lowerCaseEmail = email.toLowerCase();

    // 2. Najdeme kód v databázi
    const loginCode = await prisma.loginCode.findUnique({
      where: { email: lowerCaseEmail },
    });

    // 3. Ověříme platnost kódu
    // Z bezpečnostních důvodů vracíme obecnou chybu, ale interně si můžeme logovat konkrétní důvod.
    if (!loginCode || loginCode.used) {
      console.warn(`Pokus o ověření s neexistujícím nebo již použitým kódem pro e-mail: ${lowerCaseEmail}`);
      return res.status(400).json({ error: 'Neplatný ověřovací kód.' });
    }

    // Bezpečné porovnání kódů proti "timing attacks"
    const isMatch = crypto.timingSafeEqual(
      Buffer.from(loginCode.code),
      Buffer.from(code)
    );

    if (!isMatch) {
      console.warn(`Pokus o ověření s nesprávným kódem pro e-mail: ${lowerCaseEmail}`);
      return res.status(400).json({ error: 'Neplatný ověřovací kód.' });
    }

    if (new Date() > loginCode.expiresAt) {
      return res.status(400).json({ error: 'Platnost ověřovacího kódu vypršela.' });
    }

    // 4. Vše je v pořádku. Provedeme přihlášení v rámci transakce.
    // Transakce zajistí, že se obě operace (označení kódu a aktualizace uživatele) provedou úspěšně, nebo žádná.
    const user = await prisma.$transaction(async (tx) => {
      // Označíme kód jako použitý
      await tx.loginCode.update({
        where: { email: lowerCaseEmail },
        data: { used: true },
      });

      // Aktualizujeme uživatele (nastavíme `verified: true`) a vrátíme jeho data
      const updatedUser = await tx.user.update({
        where: { email: lowerCaseEmail },
        data: { verified: true },
      });

      return updatedUser;
    });

    // 5. Vygenerujeme JWT token
    const token = jwt.sign({ email: user.email }, process.env.JWT_SECRET, {
      expiresIn: '7d', // Token bude platný 7 dní
    });

    res.status(200).json({ message: 'Přihlášení bylo úspěšné.', token, user });
  } catch (error) {
    console.error('Chyba při ověřování kódu:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};

/**
 * Získá aktuálního přihlášeného uživatele.
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Middleware přidá req.user.email do requestu.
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
 * Odhlásí uživatele.
 * Vyžaduje JWT token v Authorization headeru (middleware authenticateToken).
 * Middleware ověří token a přidá req.user.email do requestu.
 */
export const logout = async (req, res) => {
  try {
    // Email uživatele je dostupný z middleware (req.user.email)
    // Můžeme logovat odhlášení (volitelné)
    console.log(`Uživatel ${req.user.email} se odhlásil`);

    // Vrátíme úspěšnou odpověď
    // Frontend by měl smazat token z localStorage/sessionStorage
    res.status(200).json({ message: 'Odhlášení bylo úspěšné.' });
  } catch (error) {
    console.error('Chyba při odhlášení:', error);
    res.status(500).json({ error: 'Při zpracování požadavku nastala interní chyba serveru.' });
  }
};