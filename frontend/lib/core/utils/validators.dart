class Validators {
  /// Validuje e-mail z domény @vse.cz
  static String? validateVseEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'E-mail je povinný';
    }
    
    final trimmedValue = value.trim().toLowerCase();
    
    // Kontrola obecného formátu emailu
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(trimmedValue)) {
      return 'Zadejte platný e-mail';
    }
    
    // Kontrola domény @vse.cz
    if (!trimmedValue.endsWith('@vse.cz')) {
      return 'E-mail musí být z domény @vse.cz';
    }
    
    return null;
  }
  
  /// Validuje 6místný ověřovací kód
  static String? validateCode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Kód je povinný';
    }
    
    // Očistit kód - odstranit mezery a jiné znaky
    final cleanedCode = value.trim().replaceAll(RegExp(r'[^0-9]'), '');
    
    if (cleanedCode.isEmpty) {
      return 'Kód musí obsahovat čísla';
    }
    
    if (cleanedCode.length != 6) {
      return 'Kód musí být 6místné číslo';
    }
    
    if (!RegExp(r'^\d{6}$').hasMatch(cleanedCode)) {
      return 'Kód musí být 6místné číslo';
    }
    
    return null;
  }
  
  /// Validuje povinné textové pole
  static String? validateRequired(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'Pole'} je povinné';
    }
    return null;
  }
  
  /// Validuje číslo v rozsahu
  static String? validateNumberRange(
    String? value, {
    int? min,
    int? max,
    String? fieldName,
  }) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? 'Pole'} je povinné';
    }
    
    final number = int.tryParse(value);
    if (number == null) {
      return '${fieldName ?? 'Pole'} musí být číslo';
    }
    
    if (min != null && number < min) {
      return '${fieldName ?? 'Pole'} musí být alespoň $min';
    }
    
    if (max != null && number > max) {
      return '${fieldName ?? 'Pole'} musí být maximálně $max';
    }
    
    return null;
  }
}

