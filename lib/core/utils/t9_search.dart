class T9Search {
  static const Map<String, String> _charToDigit = {
    'a': '2', 'b': '2', 'c': '2',
    'd': '3', 'e': '3', 'f': '3',
    'g': '4', 'h': '4', 'i': '4',
    'j': '5', 'k': '5', 'l': '5',
    'm': '6', 'n': '6', 'o': '6',
    'p': '7', 'q': '7', 'r': '7', 's': '7',
    't': '8', 'u': '8', 'v': '8',
    'w': '9', 'x': '9', 'y': '9', 'z': '9',
  };

  /// Converts a contact name into its corresponding T9 digit sequence
  static String nameToT9(String name) {
    final buffer = StringBuffer();
    for (int i = 0; i < name.length; i++) {
      final char = name[i].toLowerCase();
      if (_charToDigit.containsKey(char)) {
        buffer.write(_charToDigit[char]);
      } else if (RegExp(r'\d').hasMatch(char)) {
        buffer.write(char);
      }
    }
    return buffer.toString();
  }

  /// Checks if a contact name or phone number matches the T9 query string
  static bool matches(String query, String name, String phoneNumber) {
    if (query.isEmpty) return true;

    // Direct phone number substring match
    final cleanPhone = phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (cleanPhone.contains(query)) return true;

    // T9 name match
    final t9Name = nameToT9(name);
    if (t9Name.contains(query)) return true;

    // T9 word start match (e.g. initials like Carl Pei -> '27')
    final words = name.toLowerCase().split(RegExp(r'\s+'));
    for (final word in words) {
      final wordT9 = nameToT9(word);
      if (wordT9.startsWith(query)) return true;
    }

    return false;
  }
}
