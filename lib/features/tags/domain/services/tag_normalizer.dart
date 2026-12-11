/// Rules for the name of a day tag. The same rules apply when the user types a
/// name and when one comes from an imported file.
class TagNormalizer {
  const TagNormalizer._();

  static const int maxLength = 20;

  /// The name as it is stored: edges trimmed, inner runs of whitespace reduced
  /// to one space and at most [maxLength] characters. Null when nothing is
  /// left. Capitalization and accents are kept as written.
  static String? clean(String raw) {
    final collapsed = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (collapsed.isEmpty) return null;
    final runes = collapsed.runes.toList();
    if (runes.length <= maxLength) return collapsed;
    return String.fromCharCodes(runes.take(maxLength)).trimRight();
  }

  /// Key to compare two names: case and accents do not matter, so "Gym",
  /// "gym " and "GYM" are one tag and "cafe" matches "Café". Synonyms and
  /// "ß" versus "ss" are not unified.
  static String key(String name) {
    final cleaned = clean(name) ?? '';
    final buffer = StringBuffer();
    for (final rune in cleaned.toLowerCase().runes) {
      final char = String.fromCharCode(rune);
      buffer.write(_unaccented[char] ?? char);
    }
    return buffer.toString();
  }

  static bool sameTag(String a, String b) => key(a) == key(b);

  static const Map<String, String> _unaccented = {
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'å': 'a',
    'ç': 'c',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ñ': 'n',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ý': 'y',
    'ÿ': 'y',
  };
}
