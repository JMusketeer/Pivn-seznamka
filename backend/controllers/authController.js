import { prisma } from '../lib/prisma.js'; // Použijeme sdílenou instanci
import { sendVerificationCode } from '../services/emailService.js'; // Importujeme naši novou službu
import crypto from 'crypto'; // Importujeme modul pro bezpečné generování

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

    // 3. Uložení kódu do databáze
    // Používáme `upsert`, aby se pro jeden e-mail vytvořil/aktualizoval vždy jen jeden kód.
    await prisma.loginCode.upsert({
      where: { email: email.toLowerCase() }, // Ukládáme e-mail malými písmeny pro konzistenci
      update: { code, expiresAt },
      create: { email: email.toLowerCase(), code, expiresAt },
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

// Zde v budoucnu přidáme další funkce, např. pro ověření kódu.
// export const verify = async (req, res) => { ... };