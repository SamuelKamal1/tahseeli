/// The first letter of a person or company name, for the row avatar.
///
/// Works on the first rune so a name that starts with an emoji or a non-Latin
/// letter is not cut in half.
String initialOf(String name) {
  final trimmed = name.trim();
  return trimmed.isEmpty ? '?' : String.fromCharCode(trimmed.runes.first);
}
