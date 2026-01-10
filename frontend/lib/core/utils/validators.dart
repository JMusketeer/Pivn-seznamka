class Validators {
  /// Validuje e-mail (jakýkoliv platný formát)
  static String? validateVseEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'E-mail je povinný';
    }
    
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(value)) {
      return 'Zadejte platný e-mail';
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

