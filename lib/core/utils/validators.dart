/// Checks that email-like user input has the minimum shape needed for local auth.
bool isValidEmail(String value) {
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
}

/// Creates initials for profile avatars when no profile image is available.
String initialsFor(String fullName) {
  final parts = fullName
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'CC';
  return parts.take(2).map((part) => part[0].toUpperCase()).join();
}
