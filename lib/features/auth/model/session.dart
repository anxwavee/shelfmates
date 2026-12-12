class Session {
  const Session({required this.email, required this.token});

  final String email;
  final String token;
}

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Enter your email';
  if (!_emailPattern.hasMatch(email)) return 'Enter a valid email';
  return null;
}

String? validatePassword(String? value) {
  if ((value ?? '').length < 6) return 'At least 6 characters';
  return null;
}
