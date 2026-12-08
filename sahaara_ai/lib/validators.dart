final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? validateName(String? v) {
  final s = (v ?? '').trim();
  if (s.isEmpty) return 'Please enter your full name.';
  if (s.length < 2) return 'Name is too short.';
  return null;
}

String? validateEmail(String? v) {
  final s = (v ?? '').trim();
  if (s.isEmpty) return 'Please enter your email address.';
  if (!_emailRe.hasMatch(s)) return 'Enter a valid email, like name@example.com.';
  return null;
}

String? validatePassword(String? v) {
  final s = v ?? '';
  if (s.isEmpty) return 'Please enter a password.';
  if (s.length < 6) return 'Password must be at least 6 characters.';
  return null;
}

String? validateRequired(String? v, String message, {int min = 1}) {
  final s = (v ?? '').trim();
  if (s.isEmpty) return message;
  if (s.length < min) return 'This is too short.';
  return null;
}
