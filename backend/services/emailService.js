import nodemailer from 'nodemailer';
import dotenv from 'dotenv';

dotenv.config();
// 1. Vytvoříme "transportér", který se umí přihlásit k e-mailové službě.
// Konfiguraci si bere z .env souboru.
const transporter = nodemailer.createTransport({
  host: process.env.EMAIL_HOST,
  port: parseInt(process.env.EMAIL_PORT, 10),
  secure: process.env.EMAIL_SECURE === 'true', // `secure:true` je obvykle pro port 465
  auth: {
    user: process.env.EMAIL_USER,
    pass: process.env.EMAIL_PASS,
  },
});

/**
 * Odešle ověřovací kód na zadaný e-mail.
 * @param {string} email Adresa příjemce.
 * @param {string} code Ověřovací kód.
 */
export const sendVerificationCode = async (email, code) => {
  const mailOptions = {
    from: `"Piwko App" <${process.env.EMAIL_USER}>`,
    to: email,
    subject: 'Váš ověřovací kód pro Piwko',
    text: `Dobrý den,\n\nváš ověřovací kód je: ${code}\n\nTento kód vyprší za 10 minut.\n\nS pozdravem,\nTým Piwko`,
    html: `
      <h3>Dobrý den,</h3>
      <p>váš ověřovací kód je: <strong>${code}</strong></p>
      <p>Tento kód vyprší za 10 minut.</p>
      <br>
      <p>S pozdravem,</p>
      <p><strong>Tým Piwko</strong></p>
    `,
  };

  try {
    await transporter.sendMail(mailOptions);
    console.log(`Ověřovací e-mail byl úspěšně odeslán na ${email}`);
  } catch (error) {
    console.error(`Chyba při odesílání e-mailu na ${email}:`, error);
    throw new Error('Nepodařilo se odeslat ověřovací e-mail.');
  }
};