class AppConfig {
  // Změňte tuto IP adresu na IP adresu vašeho PC v lokální síti
  // Jak zjistit IP adresu:
  // Windows: ipconfig (hledej IPv4 Address)
  // Mac/Linux: ifconfig nebo ip addr (hledej inet)
  // 
  // Příklad: 'http://192.168.1.100:3000'
  // Pro localhost použijte: 'http://localhost:3000'
  // Pro emulátor Android použijte: 'http://10.0.2.2:3000'
  
  static const String baseUrl = 'http://192.168.50.101:3000'; // <-- ZMĚŇTE TUTO IP ADRESU
  
  // Automatická detekce prostředí (volitelné)
  // static const String baseUrl = _getBaseUrl();
  
  // static String _getBaseUrl() {
  //   // Pro debug build použij IP, pro release použij produkční URL
  //   const bool isDebug = bool.fromEnvironment('dart.vm.product') == false;
  //   if (isDebug) {
  //     return 'http://192.168.1.100:3000'; // Vaše lokální IP
  //   } else {
  //     return 'https://api.vasadomena.com'; // Produkční URL
  //   }
  // }
}

