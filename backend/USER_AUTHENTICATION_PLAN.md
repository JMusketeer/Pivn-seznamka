# User Authentication & Profile Management Plan

## 📋 Přehled

Tento dokument popisuje implementaci kompletního systému pro správu uživatelských profilů a autentizaci pomocí JWT tokenů. Zahrnuje:

1. **JWT Middleware** - Ověřování tokenů pro chráněné routy
2. **User Profile Endpoints** - Vytvoření a aktualizace profilu
3. **Authentication Endpoints** - Získání aktuálního uživatele a odhlášení
4. **Reference Data Endpoints** - Získání seznamu genderů pro výběr v profilu

---

## 🎯 Cíle

- Implementovat middleware pro ověřování JWT tokenů
- Umožnit uživatelům vytvořit a aktualizovat svůj profil
- Zajistit, že pouze přihlášení uživatelé mohou přistupovat k chráněným endpointům
- Poskytnout endpointy pro získání aktuálního uživatele a odhlášení

---

## 📋 Fáze implementace

### Fáze 1: JWT Middleware

#### 1.1 Vytvoření middleware souboru
**Soubor:** `backend/middleware/authMiddleware.js`

**Funkce:** `authenticateToken(req, res, next)`

**Logika:**
1. Získá token z `Authorization` headeru ve formátu: `Bearer <token>`
2. Pokud token chybí → vrátí `401 Unauthorized`
3. Ověří token pomocí `jwt.verify()` s `JWT_SECRET`
4. Pokud je token neplatný/vypršel → vrátí `401 Unauthorized`
5. Pokud je token platný → přidá `req.user = { email: decoded.email }` do requestu
6. Zavolá `next()` pro pokračování

**Implementace:**
```javascript
import jwt from 'jsonwebtoken';

export const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1]; // Bearer TOKEN

  if (!token) {
    return res.status(401).json({ error: 'Přístup zamítnut. Token chybí.' });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = { email: decoded.email };
    next();
  } catch (error) {
    return res.status(401).json({ error: 'Neplatný nebo vypršený token.' });
  }
};
```

---

### Fáze 2: Authentication Endpoints

#### 2.1 GET `/api/auth/me` - Získání aktuálního uživatele
**Vyžaduje:** JWT token (middleware `authenticateToken`)

**Controller:** `getCurrentUser` v `authController.js`

**Logika:**
1. Middleware ověří token a přidá `req.user.email`
2. Najde uživatele v databázi podle emailu
3. Zahrne vztah `gender` (join)
4. Vrátí kompletní data uživatele

**Request:**
```
GET /api/auth/me
Headers:
  Authorization: Bearer <jwt-token>
```

**Response (Success - 200):**
```json
{
  "email": "user@example.com",
  "name": "Jan",
  "surname": "Novák",
  "faculty": 4,
  "field": "AI",
  "semester": 3,
  "favBeer": "Plzeň",
  "verified": true,
  "gender": {
    "id": 1,
    "type": "Muž"
  }
}
```

**Response (Error - 401):**
```json
{
  "error": "Neplatný nebo vypršený token."
}
```

**Response (Error - 404):**
```json
{
  "error": "Uživatel nenalezen."
}
```

#### 2.2 POST `/api/auth/logout` - Odhlášení
**Vyžaduje:** JWT token (middleware `authenticateToken`)

**Controller:** `logout` v `authController.js`

**Logika:**
1. Middleware ověří token
2. Vrátí úspěšnou odpověď
3. **Poznámka:** JWT je stateless, takže skutečné "odhlášení" probíhá na frontendu (smazání tokenu z localStorage). Tento endpoint slouží hlavně pro logování nebo případnou invalidaci tokenu v blacklistu (pokud byste to chtěli implementovat později).

**Request:**
```
POST /api/auth/logout
Headers:
  Authorization: Bearer <jwt-token>
```

**Response (Success - 200):**
```json
{
  "message": "Odhlášení bylo úspěšné."
}
```

---

### Fáze 3: User Profile Endpoints

#### 3.1 PUT `/api/user/profile` - Vytvoření/aktualizace profilu
**Vyžaduje:** JWT token (middleware `authenticateToken`)

**Controller:** `updateProfile` v `userController.js`

**Request Body:**
```json
{
  "name": "Jan",
  "surname": "Novák",
  "faculty": 4,
  "field": "AI",
  "semester": 3,
  "favBeer": "Plzeň",
  "idGender": 1
}
```

**Validace:**
- `name`, `surname`: max 100 znaků (podle Prisma schema)
- `faculty`: číslo (1-10 nebo podle vašich fakult)
- `field`: text (volitelné)
- `semester`: číslo (1-10, volitelné)
- `favBeer`: text (volitelné)
- `idGender`: musí existovat v tabulce `gender` (ověřit v DB)

**Logika:**
1. Middleware ověří token a přidá `req.user.email`
2. Validuje vstupní data
3. Ověří, že `idGender` existuje v databázi (pokud je poskytnut)
4. Aktualizuje uživatele v databázi podle emailu z tokenu
5. Zahrne vztah `gender` při vracení dat
6. Vrátí aktualizovaného uživatele

**Request:**
```
PUT /api/user/profile
Headers:
  Authorization: Bearer <jwt-token>
  Content-Type: application/json
Body:
  {
    "name": "Jan",
    "surname": "Novák",
    "faculty": 4,
    "field": "AI",
    "semester": 3,
    "favBeer": "Plzeň",
    "idGender": 1
  }
```

**Response (Success - 200):**
```json
{
  "message": "Profil byl úspěšně aktualizován.",
  "user": {
    "email": "user@example.com",
    "name": "Jan",
    "surname": "Novák",
    "faculty": 4,
    "field": "AI",
    "semester": 3,
    "favBeer": "Plzeň",
    "verified": true,
    "gender": {
      "id": 1,
      "type": "Muž"
    }
  }
}
```

**Response (Error - 400):**
```json
{
  "error": "Neplatná data. Gender s ID 5 neexistuje."
}
```

**Response (Error - 401):**
```json
{
  "error": "Neplatný nebo vypršený token."
}
```

---

### Fáze 4: Reference Data Endpoints

#### 4.1 GET `/api/genders` - Získání seznamu genderů
**Vyžaduje:** Žádné (veřejný endpoint)

**Controller:** `getGenders` v `userController.js` nebo `genderController.js`

**Logika:**
1. Získá všechny gendery z databáze
2. Vrátí seznam

**Request:**
```
GET /api/genders
```

**Response (Success - 200):**
```json
[
  {
    "id": 1,
    "type": "Muž"
  },
  {
    "id": 2,
    "type": "Žena"
  }
]
```

---

## 📁 Struktura souborů

```
backend/
├── middleware/
│   └── authMiddleware.js          # JWT ověřování middleware
├── controllers/
│   ├── authController.js          # register, verify, me, logout
│   └── userController.js          # updateProfile, getGenders
├── routes/
│   ├── authRoutes.js              # /api/auth/*
│   └── userRoutes.js              # /api/user/*
└── index.js                        # přidá userRoutes
```

---

## 🔧 Implementační kroky

### Krok 1: Vytvoření middleware
1. Vytvoř složku `middleware/`
2. Vytvoř `authMiddleware.js` s funkcí `authenticateToken`
3. Exportuj middleware

### Krok 2: Rozšíření authController
1. Přidej funkci `getCurrentUser` do `authController.js`
2. Přidej funkci `logout` do `authController.js`
3. Aktualizuj `authRoutes.js` - přidej routy:
   - `GET /me` (s middleware)
   - `POST /logout` (s middleware)

### Krok 3: Vytvoření userController
1. Vytvoř `userController.js`
2. Implementuj `updateProfile` funkci
3. Implementuj `getGenders` funkci (nebo přesuň do samostatného controlleru)

### Krok 4: Vytvoření userRoutes
1. Vytvoř `userRoutes.js`
2. Přidej routy:
   - `PUT /profile` (s middleware)
   - `GET /genders` (bez middleware - veřejný)

### Krok 5: Propojení v index.js
1. Importuj `userRoutes`
2. Přidej `app.use('/api/user', userRoutes)`

---

## 🔒 Bezpečnost

### JWT Token
- Token se posílá v headeru: `Authorization: Bearer <token>`
- Token obsahuje email uživatele
- Token má platnost 7 dní (nastaveno v `authController.js`)
- Token se ověřuje pomocí `JWT_SECRET` z `.env`

### Middleware
- Všechny chráněné routy musí používat `authenticateToken` middleware
- Pokud token chybí nebo je neplatný → `401 Unauthorized`
- Po úspěšném ověření je `req.user.email` dostupný v controlleru

### Validace
- Validace vstupních dat v `updateProfile`
- Ověření existence `idGender` v databázi
- Kontrola délky stringů (max 100 znaků pro name/surname)

---

## 📝 Testování

### Test 1: GET /api/auth/me
- [ ] S platným tokenem → vrátí data uživatele
- [ ] Bez tokenu → 401 Unauthorized
- [ ] S neplatným tokenem → 401 Unauthorized
- [ ] S vypršeným tokenem → 401 Unauthorized

### Test 2: POST /api/auth/logout
- [ ] S platným tokenem → 200 OK
- [ ] Bez tokenu → 401 Unauthorized

### Test 3: PUT /api/user/profile
- [ ] S platným tokenem a validními daty → aktualizuje profil
- [ ] S neplatným `idGender` → 400 Bad Request
- [ ] Bez tokenu → 401 Unauthorized
- [ ] S neúplnými daty → aktualizuje jen poskytnutá pole

### Test 4: GET /api/genders
- [ ] Bez tokenu → vrátí seznam genderů (veřejný endpoint)
- [ ] Vrátí všechny gendery z databáze

---

## 🚀 Použití na frontendu

### Přihlášení
```javascript
// 1. Získání tokenu po ověření kódu
const response = await fetch('/api/auth/verify', {
  method: 'POST',
  body: JSON.stringify({ email, code })
});
const { token } = await response.json();

// 2. Uložení tokenu
localStorage.setItem('token', token);
```

### Získání aktuálního uživatele
```javascript
const token = localStorage.getItem('token');
const response = await fetch('/api/auth/me', {
  headers: {
    'Authorization': `Bearer ${token}`
  }
});
const user = await response.json();
```

### Aktualizace profilu
```javascript
const token = localStorage.getItem('token');
const response = await fetch('/api/user/profile', {
  method: 'PUT',
  headers: {
    'Authorization': `Bearer ${token}`,
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    name: 'Jan',
    surname: 'Novák',
    faculty: 4,
    field: 'AI',
    semester: 3,
    favBeer: 'Plzeň',
    idGender: 1
  })
});
```

### Odhlášení
```javascript
const token = localStorage.getItem('token');
await fetch('/api/auth/logout', {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${token}`
  }
});
// Smazat token z localStorage
localStorage.removeItem('token');
```

---

## ✅ Checklist implementace

- [ ] Vytvořit `middleware/authMiddleware.js`
- [ ] Přidat `getCurrentUser` do `authController.js`
- [ ] Přidat `logout` do `authController.js`
- [ ] Aktualizovat `authRoutes.js` (přidat `/me` a `/logout`)
- [ ] Vytvořit `controllers/userController.js`
- [ ] Implementovat `updateProfile` funkci
- [ ] Implementovat `getGenders` funkci
- [ ] Vytvořit `routes/userRoutes.js`
- [ ] Přidat routy do `userRoutes.js`
- [ ] Propojit `userRoutes` v `index.js`
- [ ] Otestovat všechny endpointy
- [ ] Dokumentovat změny

---

## 📌 Poznámky

1. **Email se nemění** - Email je primární klíč (`@id`), takže se nemůže změnit. Aktualizují se jen ostatní pole.

2. **Volitelná pole** - Všechna pole kromě `email` jsou volitelná (`String?`, `Int?`). Uživatel může aktualizovat jen některá pole.

3. **Gender validace** - Před aktualizací `idGender` je nutné ověřit, že gender s daným ID existuje v databázi.

4. **Stateless JWT** - JWT tokeny jsou stateless, takže odhlášení je hlavně na frontendu (smazání tokenu). Pokud byste chtěli implementovat blacklist pro invalidaci tokenů, bylo by potřeba přidat databázovou tabulku pro ukládání invalidovaných tokenů.

5. **Middleware pořadí** - Middleware `authenticateToken` musí být přidán před controller funkce v routách.

---

## 🔄 Budoucí vylepšení (volitelné)

- **Token refresh mechanism** - Prodloužení platnosti tokenu bez nutnosti nového přihlášení
- **Blacklist pro tokeny** - Invalidace tokenů při odhlášení
- **Rate limiting** - Ochrana proti spamování endpointů
- **Email změna** - Pokud byste chtěli umožnit změnu emailu (vyžaduje změnu v Prisma schema)
- **Profilové obrázky** - Nahrávání a ukládání profilových obrázků
- **Historie změn** - Sledování změn v profilu

---

**Datum vytvoření:** 27. prosince 2025  
**Autor:** Development Team  
**Verze:** 1.0

