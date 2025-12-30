# Frontend Development Notes - Flutter Aplikace

## 📋 Přehled projektu
Mobilní aplikace pro párování uživatelů do skupin a hlasování o hospodách. Frontend postaven na Flutter 3.24+ s Material 3, TypeScript backend s Prismou.

---

## 🎯 DOPORUČENÉ POŘADÍ IMPLEMENTACE

Tento dokument je organizován podle logického pořadí implementace. Postupuj sekvenčně podle fází:

- **Fáze 1: Základy** - Architektura, dependencies, error handling
- **Fáze 2: Autentizace** - Registrace, login, token management
- **Fáze 3: Základní UI a navigace** - Komponenty, navigace, lokalizace
- **Fáze 4: Hlavní funkcionality** - Profil, lobby, skupiny, hlasování, historie
- **Fáze 5: Vylepšení a optimalizace** - UX, notifikace, testing, deployment

---

# FÁZE 1: ZÁKLADY

## 🏗️ 1. ARCHITEKTURA A ZÁKLADNÍ SETUP

### 1.1 Projektová struktura
- [ ] Vytvořit čistou architekturu s vrstvami:
  - [ ] `lib/presentation/` - UI vrstva (screens, widgets)
  - [ ] `lib/application/` - State management (blocs/cubits, providers)
  - [ ] `lib/domain/` - Business logika (entities, repositories interfaces)
  - [ ] `lib/data/` - Data vrstva (API client, repositories implementation, models)
  - [ ] `lib/core/` - Sdílené utility (constants, errors, extensions, utils)
  - [ ] `lib/theme/` - ✅ Hotovo (app_theme.dart)

### 1.2 State Management
- [ ] Rozhodnout se pro state management (Bloc/Cubit, Riverpod, Provider)
- [ ] Nastavit dependency injection (get_it, injectable, nebo Riverpod)
- [ ] Vytvořit base classes pro state management

### 1.3 Networking
- [ ] Přidat `dio` nebo `http` package pro API komunikaci
- [ ] Vytvořit `lib/data/datasources/api_client.dart`
- [ ] Implementovat interceptory pro:
  - [ ] JWT token handling
  - [ ] Error handling
  - [ ] Request/Response logging
- [ ] Vytvořit base API service class

### 1.4 Lokální úložiště
- [ ] Přidat `flutter_secure_storage` pro tokeny
- [ ] Přidat `shared_preferences` pro jednoduchá data (theme preference, atd.)
- [ ] Vytvořit storage service wrapper

### 1.5 Error Handling
- [ ] Vytvořit custom exception classes v `lib/core/errors/`
- [ ] Implementovat error handling middleware
- [ ] Vytvořit error display widgets

---

## 📦 2. DEPENDENCIES

### 2.1 Přidat potřebné balíčky
- [ ] `dio` nebo `http` - HTTP client
- [ ] `flutter_secure_storage` - Secure storage pro tokeny
- [ ] `shared_preferences` - Jednoduché preference
- [ ] `flutter_bloc` nebo `riverpod` - State management
- [ ] `get_it` nebo `injectable` - Dependency injection
- [ ] `go_router` nebo `auto_route` - Navigation
- [ ] `firebase_messaging` nebo `flutter_local_notifications` - Notifikace
- [ ] `intl` - Lokalizace a formátování
- [ ] `cached_network_image` - Image caching (pokud budou obrázky)
- [ ] `shimmer` - Skeleton loading efekty
- [ ] `logger` - Logging
- [ ] `equatable` - Value equality
- [ ] `freezed` - Immutable classes (volitelné)

### 2.2 Dev dependencies
- [ ] `flutter_test` - Unit/widget testing
- [ ] `mockito` nebo `mocktail` - Mocking
- [ ] `build_runner` - Code generation

---

## 🧪 3. VALIDACE A ERROR HANDLING

### 3.1 Form validace
- [ ] Email validace (@vse.cz)
- [ ] Number validace (počet piv, velikost skupiny)
- [ ] Required field validace
- [ ] Min/max hodnoty validace
- [ ] Custom validátory

### 3.2 Error messages
- [ ] User-friendly error messages v češtině
- [ ] Network error handling
- [ ] Server error handling (400, 401, 403, 404, 500)
- [ ] Timeout handling
- [ ] Offline error handling

### 3.3 Error display
- [ ] Snackbar pro jednoduché chyby
- [ ] Dialog pro kritické chyby
- [ ] Inline error messages ve formulářích
- [ ] Error states pro screens

---

# FÁZE 2: AUTENTIZACE

## 🔐 4. AUTENTIZACE A REGISTRACE

### 4.1 Email validace
- [ ] Vytvořit email validátor pro doménu `@vse.cz`
- [ ] Implementovat regex validaci
- [ ] Vytvořit custom TextFormField s validací

### 4.2 Registrace flow
- [ ] **Screen: Registrace**
  - [ ] Formulář s poli:
    - [ ] Email (s validací @vse.cz)
    - [ ] Jméno
    - [ ] Příjmení
    - [ ] Fakulta (dropdown/selector)
    - [ ] Obor (dropdown/selector)
    - [ ] Semestr (number input)
    - [ ] Oblíbené pivo (text input)
    - [ ] Pohlaví (radio buttons/dropdown)
  - [ ] Validace všech polí
  - [ ] Submit button s loading state
  - [ ] Error handling (duplicitní email, neplatný formát)

- [ ] **Screen: Verifikace kódu**
  - [ ] Input pro 6-místný kód
  - [ ] Auto-focus a auto-submit při zadání 6 číslic
  - [ ] Resend code button s cooldown timerem
  - [ ] Error handling (špatný kód, expirovaný kód)
  - [ ] Success handling a redirect na profil/home

- [ ] **API Integration**
  - [ ] POST `/auth/register` - odeslání registračních dat
  - [ ] POST `/auth/verify` - ověření kódu
  - [ ] POST `/auth/resend-code` - znovuodeslání kódu

### 4.3 Přihlášení flow
- [ ] **Screen: Login**
  - [ ] Email input (s validací @vse.cz)
  - [ ] Submit button
  - [ ] Link na registraci

- [ ] **Screen: Verifikace kódu (stejný jako u registrace)**
  - [ ] Reuse verifikačního screenu
  - [ ] Různé API endpointy

- [ ] **API Integration**
  - [ ] POST `/auth/login` - odeslání emailu
  - [ ] POST `/auth/verify` - ověření kódu pro login
  - [ ] Uložení JWT tokenu do secure storage

### 4.4 Token management
- [ ] Implementovat token refresh mechanismus
- [ ] Auto-logout při expirovaném tokenu
- [ ] Token interceptor v API clientu

### 4.5 Auth State Management
- [ ] Vytvořit AuthBloc/Cubit
- [ ] States: Unauthenticated, Authenticated, Loading
- [ ] Events: Login, Logout, CheckAuthStatus
- [ ] Integrace s MaterialApp (navigace podle auth stavu)

---

# FÁZE 3: ZÁKLADNÍ UI A NAVIGACE

## 🎨 5. UI KOMPONENTY A DESIGN SYSTÉM

### 5.1 Typografie
- [ ] Definovat text styles v `app_theme.dart`:
  - [ ] Headline styles (H1-H6)
  - [ ] Body text styles
  - [ ] Caption styles
  - [ ] Button text styles
- [ ] Aplikovat typografii napříč aplikací

### 5.2 Základní custom komponenty
- [ ] **Input komponenty:**
  - [ ] Custom TextField s validací
  - [ ] Email TextField s @vse.cz validací
  - [ ] Number TextField
  - [ ] Dropdown/Selector komponenta

- [ ] **Button komponenty:**
  - [ ] Primary button
  - [ ] Secondary button
  - [ ] Text button
  - [ ] Icon button
  - [ ] Loading states pro všechny

- [ ] **Loading komponenty:**
  - [ ] Skeleton loaders pro:
    - [ ] Seznamy
    - [ ] Karty
    - [ ] Profil
  - [ ] Shimmer effect

- [ ] **Empty states:**
  - [ ] Empty history
  - [ ] Empty group
  - [ ] No pubs

- [ ] **Dialog/Sheet komponenty:**
  - [ ] Confirmation dialog
  - [ ] Error dialog
  - [ ] Success dialog

### 5.3 Pokročilé komponenty (lze dělat později)
- [ ] **Card komponenty:**
  - [ ] Group card
  - [ ] User card
  - [ ] Pub card s hlasováním

- [ ] **List komponenty:**
  - [ ] User list item
  - [ ] Pub list item s vote button
  - [ ] Group history item

- [ ] **Report user sheet** (pro historii skupin)

### 5.4 Liquid glass efekty (volitelné)
- [ ] Zkoumat možnosti implementace glassmorphism
- [ ] Aplikovat na vybrané komponenty (cards, dialogs)

### 5.5 Material 3 komponenty
- [ ] Použít Material 3 komponenty kde je to možné
- [ ] Customizovat podle design systému

---

## 🧭 6. NAVIGACE

### 6.1 Navigation setup
- [ ] Rozhodnout se pro navigaci (go_router, auto_route, nebo standard Navigator)
- [ ] Definovat route strukturu
- [ ] Vytvořit route constants

### 6.2 Route definice
- [ ] `/login` - Přihlášení
- [ ] `/register` - Registrace
- [ ] `/verify` - Verifikace kódu
- [ ] `/profile` - Profil
- [ ] `/lobby/register` - Registrace do lobby
- [ ] `/lobby/my-request` - Moje registrace
- [ ] `/group/current` - Aktuální skupina
- [ ] `/group/voting` - Hlasování o hospodě
- [ ] `/groups/history` - Historie skupin
- [ ] `/groups/{id}` - Detail skupiny

### 6.3 Navigation guards
- [ ] Auth guard (redirect na login pokud není přihlášen)
- [ ] Group guard (redirect pokud nemá skupinu)
- [ ] Deadline guard (prevence akcí po deadline)

### 6.4 Deep linking
- [ ] Konfigurovat deep links
- [ ] Handling notifikačních deep links
- [ ] Handling URL deep links

---

## 🌍 7. LOKALIZACE

### 7.1 Setup lokalizace
- [ ] Přidat `flutter_localizations` do pubspec.yaml
- [ ] Konfigurovat `MaterialApp` s podporou lokalizace
- [ ] Vytvořit `lib/l10n/` strukturu

### 7.2 Překlady
- [ ] Vytvořit `app_cs.arb` (čeština)
- [ ] Vytvořit `app_en.arb` (angličtina)
- [ ] Přeložit všechny texty:
  - [ ] Screens titles
  - [ ] Button labels
  - [ ] Error messages
  - [ ] Success messages
  - [ ] Form labels
  - [ ] Placeholders
  - [ ] Dialog messages

### 7.3 Lokalizace v kódu
- [ ] Použít `AppLocalizations.of(context)` napříč aplikací
- [ ] Nahradit všechny hardcoded stringy

---

# FÁZE 4: HLAVNÍ FUNKCIONALITY

## 👤 8. SPRÁVA PROFILU

### 8.1 Profil screen
- [ ] **Screen: Profil**
  - [ ] Zobrazení aktuálních údajů:
    - [ ] Jméno a příjmení (read-only)
    - [ ] Email (read-only)
    - [ ] Fakulta (editable)
    - [ ] Obor (editable)
    - [ ] Semestr (read-only nebo editable?)
    - [ ] Oblíbené pivo (editable)
    - [ ] Pohlaví (editable)
  - [ ] Edit mode toggle
  - [ ] Save button s loading state
  - [ ] Cancel button
  - [ ] Logout button

### 8.2 API Integration
- [ ] GET `/user/profile` - načtení profilu
- [ ] PUT `/user/profile` - aktualizace profilu
- [ ] Validace změn před odesláním

### 8.3 State Management
- [ ] UserBloc/Cubit pro správu uživatelských dat
- [ ] Cache uživatelských dat v paměti

---

## 🎯 9. LOBBY A REGISTRACE DO SKUPIN

### 9.1 Lobby registrace screen
- [ ] **Screen: Nová registrace do lobby**
  - [ ] Formulář s poli:
    - [ ] Počet piv (number input, min: 1)
    - [ ] Místo (dropdown: JM, Žižkov, Jindřichův Hradec)
    - [ ] Velikost skupiny (number input, min: 2)
    - [ ] Stejné pohlaví (switch/toggle)
  - [ ] Validace formuláře
  - [ ] Submit button
  - [ ] Zobrazení deadline (čas uzavření registrací)
  - [ ] Countdown timer do deadline

### 9.2 Správa registrace screen
- [ ] **Screen: Moje registrace**
  - [ ] Zobrazení aktuálních parametrů registrace
  - [ ] Edit button (otevře editaci)
  - [ ] Cancel registration button s potvrzovacím dialogem
  - [ ] Status indikátor (Čeká na párování, Párování probíhá, atd.)
  - [ ] Deadline countdown

### 9.3 API Integration
- [ ] POST `/lobby/register` - vytvoření registrace
- [ ] GET `/lobby/my-request` - načtení aktuální registrace
- [ ] PUT `/lobby/my-request` - aktualizace registrace
- [ ] DELETE `/lobby/my-request` - zrušení registrace
- [ ] GET `/lobby/deadline` - načtení deadline

### 9.4 State Management
- [ ] LobbyBloc/Cubit pro správu registrace
- [ ] Real-time updates (polling nebo WebSocket) pro status změny

### 9.5 Error Handling
- [ ] Handling: registrace po vypršení deadline
- [ ] Handling: zrušení registrace po vypršení deadline
- [ ] Informativní zprávy pro uživatele

---

## 👥 10. SKUPINY

### 10.1 Zobrazení skupiny screen
- [ ] **Screen: Moje skupina**
  - [ ] Header s informacemi:
    - [ ] Počet piv
    - [ ] Místo
    - [ ] Počet lidí ve skupině
    - [ ] Gender skupiny
  - [ ] Seznam členů skupiny:
    - [ ] Avatar/initials
    - [ ] Jméno
    - [ ] Fakulta
    - [ ] Oblíbené pivo
  - [ ] Status indikátor (Otevřená, Uzamčená)
  - [ ] Navigace na hlasování o hospodě
  - [ ] Zobrazení vybrané hospody (pokud už je uzamčeno)

### 10.2 API Integration
- [ ] GET `/group/current` - načtení aktuální skupiny
- [ ] GET `/group/{id}` - detail skupiny
- [ ] WebSocket/polling pro real-time updates (noví členové, uzamčení)

### 10.3 State Management
- [ ] GroupBloc/Cubit pro správu skupin
- [ ] Real-time sync s backendem

---

## 🍺 11. HLASOVÁNÍ O HOSPODĚ

### 11.1 Hlasování screen
- [ ] **Screen: Výběr hospody**
  - [ ] Seznam navržených hospod:
    - [ ] Název hospody
    - [ ] Počet hlasů
    - [ ] Progress bar nebo vizualizace hlasů
    - [ ] Vote button pro každou hospodu
    - [ ] Indikátor vlastního hlasu
  - [ ] Input pro přidání nové hospody:
    - [ ] TextField pro název
    - [ ] Add button
    - [ ] Validace (minimální délka, atd.)
  - [ ] Deadline countdown
  - [ ] Zobrazení vítězné hospody (po uzamčení)

### 11.2 API Integration
- [ ] GET `/group/{id}/pubs` - načtení seznamu hospod
- [ ] POST `/group/{id}/pubs` - přidání nové hospody
- [ ] POST `/group/{id}/pubs/{pubId}/vote` - hlasování
- [ ] GET `/group/{id}/voting-deadline` - deadline pro hlasování

### 11.3 State Management
- [ ] VotingBloc/Cubit pro správu hlasování
- [ ] Real-time updates hlasů (polling nebo WebSocket)

### 11.4 Error Handling
- [ ] Handling: přidání hospody po deadline
- [ ] Handling: hlasování po deadline
- [ ] Validace duplicitních názvů hospod

---

## 📜 12. HISTORIE SKUPIN

### 12.1 Historie screen
- [ ] **Screen: Předchozí skupiny**
  - [ ] Seznam předchozích skupin (ListView/GridView):
    - [ ] Karta skupiny s:
      - [ ] Datum
      - [ ] Místo
      - [ ] Počet piv
      - [ ] Počet lidí
      - [ ] Gender
      - [ ] Vybraná hospoda
      - [ ] Status (Úspěšná, Zrušená, atd.)
  - [ ] Pull-to-refresh
  - [ ] Pagination nebo infinite scroll
  - [ ] Empty state (žádné předchozí skupiny)

### 12.2 Detail skupiny screen
- [ ] **Screen: Detail předchozí skupiny**
  - [ ] Všechny informace o skupině
  - [ ] Seznam členů s možností nahlášení
  - [ ] Report button u každého člena

### 12.3 Nahlášení uživatele
- [ ] **Dialog/Sheet: Nahlášení**
  - [ ] Seznam důvodů (radio buttons):
    - [ ] Smrdí
    - [ ] Nepřišel
    - [ ] Obtěžování
    - [ ] Jiné pohlaví než uvedeno
  - [ ] Volitelné textové pole pro dodatečné informace
  - [ ] Submit button
  - [ ] Cancel button

### 12.4 API Integration
- [ ] GET `/groups/history` - načtení historie skupin
- [ ] GET `/groups/{id}` - detail skupiny
- [ ] POST `/users/{userId}/report` - nahlášení uživatele

### 12.5 State Management
- [ ] HistoryBloc/Cubit pro správu historie
- [ ] Cache mechanismus pro rychlejší načítání

---

# FÁZE 5: VYLEPŠENÍ A OPTIMALIZACE

## ⚡ 13. VÝKON A UX OPTIMALIZACE

### 13.1 Skeleton loading
- [ ] Implementovat skeleton loaders pro všechny asynchronní operace
- [ ] Použít `shimmer` package nebo custom implementaci

### 13.2 Debounce
- [ ] Debounce pro text inputy (hledání, validace)
- [ ] Debounce pro button clicks (prevence duplicitních requestů)
- [ ] Přidat `debounce` utility funkci

### 13.3 Image caching
- [ ] Pokud budou avatary/fotky:
  - [ ] Použít `cached_network_image`
  - [ ] Konfigurovat cache size
  - [ ] Placeholder a error widgets

### 13.4 List optimalizace
- [ ] Použít `ListView.builder` pro dlouhé seznamy
- [ ] Implementovat pagination nebo infinite scroll
- [ ] Limit počtu zobrazených položek
- [ ] Virtual scrolling pro velmi dlouhé seznamy

### 13.5 Caching strategie
- [ ] Cache API responses kde je to vhodné
- [ ] Cache user profile
- [ ] Cache group data
- [ ] Implementovat cache invalidation

### 13.6 Offline support (volitelné)
- [ ] Detekce offline stavu
- [ ] Cache kritických dat
- [ ] Queue pro offline requesty

---

## 🔔 14. NOTIFIKACE

### 14.1 Push notifikace setup
- [ ] Přidat `firebase_messaging` nebo `flutter_local_notifications`
- [ ] Konfigurovat pro iOS a Android
- [ ] Request permissions

### 14.2 Notifikační typy
- [ ] Notifikace při přidělení do skupiny
- [ ] Notifikace při uzamčení skupiny
- [ ] Notifikace při novém hlasování
- [ ] Notifikace při uzamčení hlasování
- [ ] Notifikace při deadline blížícím se

### 14.3 Notifikační handling
- [ ] Deep linking z notifikací
- [ ] Navigace na správný screen při kliknutí
- [ ] Badge count na ikoně aplikace

### 14.4 API Integration
- [ ] POST `/notifications/register-token` - registrace FCM tokenu
- [ ] WebSocket nebo polling pro real-time notifikace

---

## 📱 15. PLATFORM SPECIFIC

### 15.1 iOS specific
- [ ] Konfigurovat Info.plist
- [ ] iOS specific UI adjustments
- [ ] iOS notifikace setup
- [ ] iOS deep linking

### 15.2 Android specific
- [ ] Konfigurovat AndroidManifest.xml
- [ ] Android specific UI adjustments
- [ ] Android notifikace setup
- [ ] Android deep linking
- [ ] Material 3 theming pro Android

### 15.3 Platform detection
- [ ] Detekce platformy pro conditional rendering
- [ ] Platform-specific komponenty kde je třeba

---

## ✅ 16. TESTING

### 16.1 Unit testy
- [ ] Testy pro validátory
- [ ] Testy pro utility funkce
- [ ] Testy pro state management (Bloc/Cubit)

### 16.2 Widget testy
- [ ] Testy pro klíčové komponenty
- [ ] Testy pro formuláře
- [ ] Testy pro navigaci

### 16.3 Integration testy
- [ ] End-to-end testy pro hlavní flow:
  - [ ] Registrace → Verifikace → Profil
  - [ ] Login → Verifikace → Home
  - [ ] Lobby registrace → Skupina → Hlasování

---

## 🚀 17. BUILD A DEPLOYMENT

### 17.1 Build konfigurace
- [ ] Konfigurovat build variants (dev, staging, prod)
- [ ] Environment variables setup
- [ ] API base URL konfigurace

### 17.2 iOS build
- [ ] Konfigurovat signing
- [ ] App icons
- [ ] Launch screen
- [ ] Info.plist finalizace

### 17.3 Android build
- [ ] Konfigurovat signing
- [ ] App icons
- [ ] Splash screen
- [ ] AndroidManifest.xml finalizace

### 17.4 CI/CD (volitelné)
- [ ] Setup CI pipeline
- [ ] Automatické testy
- [ ] Automatický build

---

# PRŮŘEZOVÉ ÚKOLY

## 🔧 18. DEVELOPMENT TOOLS

### 18.1 Logging
- [ ] Setup logger (logger package)
- [ ] Log levels (debug, info, warning, error)
- [ ] Conditional logging (jen v debug módu)

### 18.2 Debugging
- [ ] Dev tools pro state inspection
- [ ] Network request inspector
- [ ] Error tracking (Sentry nebo podobné)

### 18.3 Code quality
- [ ] Setup linting rules
- [ ] Formatter (dart format)
- [ ] Code analysis

---

## 📝 19. DOKUMENTACE

### 19.1 Code documentation
- [ ] Dokumentovat všechny public API
- [ ] Přidat komentáře ke komplexním funkcím
- [ ] README pro každou hlavní složku

### 19.2 User documentation (volitelné)
- [ ] Screenshots pro App Store/Play Store
- [ ] User guide

---

## 📊 20. PRIORITIZACE

### Vysoká priorita (MVP) - Fáze 1-4
1. ✅ Architektura a základní setup (Fáze 1)
2. ✅ Dependencies (Fáze 1)
3. ✅ Error handling (Fáze 1)
4. ✅ Autentizace (Fáze 2)
5. ✅ Základní UI komponenty (Fáze 3)
6. ✅ Navigace (Fáze 3)
7. ✅ Lokalizace (Fáze 3)
8. ✅ Správa profilu (Fáze 4)
9. ✅ Lobby registrace (Fáze 4)
10. ✅ Zobrazení skupiny (Fáze 4)
11. ✅ Hlasování o hospodě (Fáze 4)

### Střední priorita - Fáze 5 (částečně)
1. Historie skupin (Fáze 4)
2. Výkon a UX optimalizace (Fáze 5)
3. Notifikace (Fáze 5)
4. Platform specific (Fáze 5)

### Nízká priorita (nice to have)
1. Nahlášení uživatele (Fáze 4 - Historie)
2. Liquid glass efekty (Fáze 3 - UI)
3. Offline support (Fáze 5 - Optimalizace)
4. Pokročilé caching (Fáze 5 - Optimalizace)
5. Unit/widget testy (Fáze 5 - Testing)
6. CI/CD (Fáze 5 - Deployment)

---

## 📌 POZNÁMKY

- Backend API endpoints budou potřeba definovat a dokumentovat
- WebSocket vs Polling - rozhodnout se pro real-time updates
- Design mockupy by pomohly s implementací UI
- Testovací data pro development
- **Důležité:** Postupuj sekvenčně podle fází, ale některé úkoly můžeš dělat paralelně (např. UI komponenty + Autentizace)

---

**Poslední aktualizace:** 2024
**Status:** Reorganizováno podle doporučeného pořadí implementace
