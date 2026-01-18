import express from 'express';
import authRoutes from './routes/authRoutes.js'; // Importujeme auth router
import userRoutes from './routes/userRoutes.js'; // Importujeme user router
import requestRoutes from './routes/requestRoutes.js'; // Importujeme request router
import referenceRoutes from './routes/referenceRoutes.js'; // Importujeme reference router
import reportRoutes from './routes/reportRoutes.js'; // Importujeme report router
import groupRoutes from './routes/groupRoutes.js'; // Importujeme group router
import pubRoutes from './routes/pubRoutes.js'; // ZUZANOOOOO
import dotenv from 'dotenv';
import { getPragueToday } from './utils/dateUtils.js';
import cron from 'node-cron';
import { runMatching } from './services/matchingService.js';
import { REQUEST_DEADLINE_HOUR, REQUEST_DEADLINE_MINUTE } from './systemVariables.js';

// Načte proměnné z .env souboru do process.env
dotenv.config();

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

//ZUZANO!!!!!
app.use('/api/pub', pubRoutes)


// --- CRON JOBS (Automatické úlohy) ---
// Nastavení automatického párování na čas deadline requestů (např. 17:00)
// Formát cronu: minuta hodina den měsíc den-v-týdnu
const cronSchedule = `${REQUEST_DEADLINE_MINUTE} ${REQUEST_DEADLINE_HOUR} * * *`;

cron.schedule(cronSchedule, async () => {
  console.log(`[CRON] Spouštím automatické párování (${new Date().toISOString()})...`);
  try {
    await runMatching();
    console.log('[CRON] Automatické párování dokončeno.');
  } catch (error) {
    console.error('[CRON] Chyba při automatickém párování:', error);
  }
}, {
  scheduled: true,
  timezone: "Europe/Prague" // Důležité: Spouštět podle českého času, ne podle času serveru (UTC)
});

console.log(`Plánovač párování nastaven na ${REQUEST_DEADLINE_HOUR}:${REQUEST_DEADLINE_MINUTE.toString().padStart(2, '0')} (Europe/Prague)`);

// 4. Spuštění serveru
// Nasloucháme na 0.0.0.0, aby byl server přístupný z jiných zařízení v síti
app.listen(port, '0.0.0.0', () => {
  console.log(`Backend server běží na http://localhost:${port}`);
  console.log(`Server je přístupný z lokální sítě na portu ${port}`);
  console.log(`Pro připojení z telefonu použijte IP adresu tohoto PC`);
  console.log(getPragueToday());
});
