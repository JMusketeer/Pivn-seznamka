import { PrismaClient } from '@prisma/client';
import express from 'express';

// 1. Inicializace
const prisma = new PrismaClient();
const app = express();
const port = 3000; // Port, na kterém server poběží

// Middleware, který umožní serveru číst JSON data v těle požadavků
app.use(express.json());

// 2. Vytvoření "root" endpointu
// Toto je jednoduchý testovací endpoint. Když v prohlížeči otevřete http://localhost:3000,
// server vám odpoví touto zprávou.
app.get('/', (req, res) => {
  res.json({ message: 'Vítejte v Piwko API!' });
});

// --- API ENDPOINTY ---

// 2.1. Endpoint pro získání všech uživatelů
// Když přijde GET požadavek na /api/users, spustí se tato funkce.
app.get('/api/users', async (req, res) => {
  try {
    // Použijeme Prisma klienta k načtení všech záznamů z tabulky 'user'.
    // Prisma se automaticky postará o připojení k databázi.
    const users = await prisma.user.findMany();
    // Odpovíme klientovi seznamem uživatelů ve formátu JSON.
    res.json(users);
  } catch (error) {
    // Pokud nastane chyba (např. databáze neběží), pošleme chybovou hlášku.
    res.status(500).json({ error: 'Nepodařilo se načíst uživatele.' });
  }
});

// 3. Spuštění serveru
app.listen(port, () => {
  console.log(`Backend server běží na http://localhost:${port}`);
});
