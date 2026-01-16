import express from 'express';
import authRoutes from './routes/authRoutes.js'; // Importujeme auth router
import userRoutes from './routes/userRoutes.js'; // Importujeme user router
import requestRoutes from './routes/requestRoutes.js'; // Importujeme request router
import referenceRoutes from './routes/referenceRoutes.js'; // Importujeme reference router
import reportRoutes from './routes/reportRoutes.js'; // Importujeme report router
import groupRoutes from './routes/groupRoutes.js'; // Importujeme group router
import dotenv from 'dotenv';

// Načte proměnné z .env souboru do process.env
dotenv.config();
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

// 1. Inicializace
const app = express();
const port = 3000; // Port, na kterém server poběží

// --- MIDDLEWARE ---
app.use(express.json());

// --- ROUTERY ---

// 2. Root endpoint pro ověření, že API běží
// Toto je jednoduchý testovací endpoint. Když v prohlížeči otevřete http://localhost:3000,
// server vám odpoví touto zprávou.
app.get('/', (req, res) => {
  res.json({ message: 'Vítejte v Piwko API!' });
});

// 3. Napojení specializovaných routerů
// Všechny routy definované v authRoutes budou mít prefix /api/auth
app.use('/api/auth', authRoutes);
// Všechny routy definované v userRoutes budou mít prefix /api/user
app.use('/api/user', userRoutes);
// Všechny routy definované v requestRoutes budou mít prefix /api/request
app.use('/api/request', requestRoutes);
// Všechny routy definované v referenceRoutes budou mít prefix /api/reference
app.use('/api/reference', referenceRoutes);
// Všechny routy definované v reportRoutes budou mít prefix /api/report
app.use('/api/report', reportRoutes);
// Všechny routy definované v groupRoutes budou mít prefix /api/group
app.use('/api/group', groupRoutes);

// 4. Spuštění serveru
// Nasloucháme na 0.0.0.0, aby byl server přístupný z jiných zařízení v síti
app.listen(port, '0.0.0.0', () => {
  console.log(`Backend server běží na http://localhost:${port}`);
  console.log(`Server je přístupný z lokální sítě na portu ${port}`);
  console.log(`Pro připojení z telefonu použijte IP adresu tohoto PC`);
  console.log(getPragueToday());
});
