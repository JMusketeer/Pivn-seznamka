import express from 'express';
import authRoutes from './routes/authRoutes.js'; // Importujeme auth router
import userRoutes from './routes/userRoutes.js'; // Importujeme user router
import dotenv from 'dotenv';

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

// 4. Spuštění serveru
// Nasloucháme na 0.0.0.0, aby byl server přístupný z jiných zařízení v síti
app.listen(port, '0.0.0.0', () => {
  console.log(`Backend server běží na http://localhost:${port}`);
  console.log(`Server je přístupný z lokální sítě na portu ${port}`);
  console.log(`Pro připojení z telefonu použijte IP adresu tohoto PC`);
});
