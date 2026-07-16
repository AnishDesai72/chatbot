// pure validator functions for input validations

/// Validates email address format and presence.
String? validateEmail(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Email is required';
  }
  
  // Basic RFC 5322 compliant regex for email validation
  final emailRegex = RegExp(r'^[\w\.\+-]+@[\w\.-]+\.[\w]{2,4}$');
  if (!emailRegex.hasMatch(value.trim())) {
    return 'Enter a valid email address';
  }
  return null;
}

/// Validates password constraints (min 8 characters, 1 uppercase, 1 lowercase, 1 digit).
String? validatePassword(String? value) {
  if (value == null || value.isEmpty) {
    return 'Password is required';
  }

  final errors = <String>[];
  if (value.length < 8) {
    errors.add('at least 8 characters');
  }
  if (!RegExp(r'[A-Z]').hasMatch(value)) {
    errors.add('one uppercase letter');
  }
  if (!RegExp(r'[a-z]').hasMatch(value)) {
    errors.add('one lowercase letter');
  }
  if (!RegExp(r'[0-9]').hasMatch(value)) {
    errors.add('one number');
  }

  if (errors.isNotEmpty) {
    return 'Password must contain: ${errors.join(", ")}.';
  }
  return null;
}

/// Validates that confirm password matches the primary password exactly.
String? validateConfirmPassword(String? password, String? confirmPassword) {
  if (confirmPassword == null || confirmPassword.isEmpty) {
    return 'Confirm password is required';
  }
  if (password != confirmPassword) {
    return 'Passwords do not match';
  }
  return null;
}

/// Validates chat message character length and presence.
String? validateChatMessage(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'Message cannot be empty';
  }
  if (value.length > 2000) {
    return 'Message cannot exceed 2000 characters';
  }
  return null;
}
