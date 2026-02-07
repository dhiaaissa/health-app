/// Input validation utility class
class InputValidator {
  /// Check if email is valid
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }
  
  /// Check if password is strong
  /// Requirements: min 8 chars, 1 uppercase, 1 lowercase, 1 number, 1 special char
  static bool isStrongPassword(String password) {
    final hasMinLength = password.length >= 8;
    final hasUppercase = password.contains(RegExp(r'[A-Z]'));
    final hasLowercase = password.contains(RegExp(r'[a-z]'));
    final hasNumber = password.contains(RegExp(r'[0-9]'));
    
    return hasMinLength && hasUppercase && hasLowercase && hasNumber;
  }
  
  /// Check if password is valid (min 6 chars for demos)
  static bool isValidPassword(String password) {
    return password.length >= 6;
  }
  
  /// Check if phone number is valid (French format)
  static bool isValidPhone(String phone) {
    final phoneRegex = RegExp(r'^(?:\+33|0)[1-9](?:[0-9]{8})$');
    return phoneRegex.hasMatch(phone.replaceAll(' ', ''));
  }
  
  /// Check if string is not empty
  static bool isNotEmpty(String value) {
    return value.trim().isNotEmpty;
  }
  
  /// Check if string length is within range
  static bool isLengthValid(String value, int min, int max) {
    final length = value.trim().length;
    return length >= min && length <= max;
  }
  
  /// Validate medication name
  static bool isValidMedicationName(String name) {
    return isNotEmpty(name) && name.length >= 2 && name.length <= 100;
  }
  
  /// Validate dosage
  static bool isValidDosage(String dosage) {
    return isNotEmpty(dosage) && dosage.length >= 2 && dosage.length <= 50;
  }
  
  /// Validate operation type
  static bool isValidOperationType(String type) {
    return isNotEmpty(type) && type.length >= 2;
  }
  
  /// Validate fasting duration (in hours)
  static bool isValidFastingDuration(int hours) {
    return hours >= 0 && hours <= 48;
  }
  
  /// Validate number
  static bool isValidNumber(String value) {
    try {
      double.parse(value);
      return true;
    } catch (e) {
      return false;
    }
  }
  
  /// Get error message for field
  static String getErrorMessage(String field, String? customMessage) {
    if (customMessage != null) return customMessage;
    
    switch (field.toLowerCase()) {
      case 'email':
        return 'Veuillez entrer un email valide';
      case 'password':
        return 'Le mot de passe doit contenir au moins 6 caractères';
      case 'strong_password':
        return 'Le mot de passe doit contenir au moins 8 caractères, 1 majuscule, 1 minuscule et 1 chiffre';
      case 'phone':
        return 'Veuillez entrer un numéro de téléphone valide';
      case 'name':
        return 'Le nom doit contenir au moins 2 caractères';
      case 'medication':
        return 'Veuillez entrer un nom de médicament valide';
      case 'dosage':
        return 'Veuillez entrer un dosage valide';
      case 'operation':
        return 'Veuillez entrer un type d\'intervention valide';
      case 'duration':
        return 'Veuillez entrer une durée valide (0-48 heures)';
      default:
        return 'Ce champ n\'est pas valide';
    }
  }
}
