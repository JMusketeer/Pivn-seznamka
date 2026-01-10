# Nastavení síťového připojení pro testování na telefonu

## 📱 Testování na fyzickém zařízení s backendem na PC

### Krok 1: Zjistěte IP adresu vašeho PC

#### Windows:
1. Otevřete Command Prompt (cmd) nebo PowerShell
2. Zadejte: `ipconfig`
3. Najděte sekci pro vaše aktivní síťové připojení (Wi-Fi nebo Ethernet)
4. Hledejte **IPv4 Address** - například `192.168.1.100`

#### Mac:
1. Otevřete Terminal
2. Zadejte: `ifconfig` nebo `ip addr`
3. Najděte aktivní síťové rozhraní (obvykle `en0` pro Wi-Fi)
4. Hledejte **inet** - například `192.168.1.100`

#### Linux:
1. Otevřete Terminal
2. Zadejte: `ip addr` nebo `ifconfig`
3. Najděte aktivní síťové rozhraní
4. Hledejte **inet** - například `192.168.1.100`

### Krok 2: Upravte konfiguraci v aplikaci

1. Otevřete soubor: `frontend/lib/core/config/app_config.dart`
2. Změňte hodnotu `baseUrl` na IP adresu vašeho PC:
   ```dart
   static const String baseUrl = 'http://192.168.1.100:3000'; // Vaše IP
   ```

### Krok 3: Ujistěte se, že backend běží a je přístupný

1. Spusťte backend server na vašem PC
2. Ověřte, že backend naslouchá na všech síťových rozhraních (ne jen localhost)
   - V Node.js/Express: `app.listen(3000, '0.0.0.0')` místo `app.listen(3000)`
   - Nebo zkontrolujte, že backend naslouchá na `0.0.0.0:3000`

### Krok 4: Zkontrolujte firewall

- Ujistěte se, že firewall na vašem PC povoluje příchozí připojení na port 3000
- Windows: Otevřete port 3000 v Windows Firewall
- Mac: Zkontrolujte System Preferences > Security & Privacy > Firewall

### Krok 5: Spusťte aplikaci na telefonu

1. Ujistěte se, že telefon je připojen ke stejné Wi-Fi síti jako PC
2. Spusťte aplikaci na telefonu
3. Aplikace by se měla připojit k backendu na vašem PC

## 🔧 Různé scénáře

### Pro Android Emulátor:
```dart
static const String baseUrl = 'http://10.0.2.2:3000';
```
(10.0.2.2 je speciální IP, která odkazuje na localhost hostitele z Android emulátoru)

### Pro iOS Simulator:
```dart
static const String baseUrl = 'http://localhost:3000';
```
(iOS Simulator sdílí localhost s Mac)

### Pro fyzické zařízení (telefon):
```dart
static const String baseUrl = 'http://192.168.1.100:3000';
```
(IP adresa vašeho PC v lokální síti)

## 🐛 Řešení problémů

### Aplikace se nemůže připojit k backendu:

1. **Zkontrolujte, že telefon a PC jsou na stejné Wi-Fi síti**
2. **Otestujte připojení:**
   - Na telefonu otevřete prohlížeč
   - Zadejte: `http://VAŠE_IP:3000` (např. `http://192.168.1.100:3000`)
   - Měli byste vidět odpověď z backendu

3. **Zkontrolujte backend:**
   - Backend by měl naslouchat na `0.0.0.0:3000`, ne jen `localhost:3000`
   - V `backend/index.js` zkontrolujte: `app.listen(3000, '0.0.0.0')`

4. **Zkontrolujte firewall:**
   - Windows: Otevřete port 3000 v Windows Firewall
   - Mac: Povolte příchozí připojení

5. **Zkontrolujte IP adresu:**
   - IP adresa se může změnit při každém připojení k Wi-Fi
   - Pokud se nepřipojuje, znovu zkontrolujte IP adresu pomocí `ipconfig`/`ifconfig`

## 📝 Poznámky

- IP adresa se může změnit, pokud se PC znovu připojí k Wi-Fi
- Pro produkci použijte statickou IP nebo DNS název
- Pro testování můžete použít služby jako ngrok pro vytvoření tunelu

