import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Both languages have to carry every key: a key missing from one map throws
/// when that language is shown.
void main() {
  Set<String> keysOf(String source, String language) {
    final start = source.indexOf("'$language': {");
    expect(start, greaterThan(-1), reason: 'no $language map');
    final end = source.indexOf('\n    },', start);
    final block = source.substring(start, end);
    return RegExp(
      r"^\s+'([A-Za-z0-9_]+)':",
      multiLine: true,
    ).allMatches(block).map((match) => match.group(1)!).toSet();
  }

  test('Arabic and English carry the same keys', () {
    final source = File('lib/core/l10n/app_strings.dart').readAsStringSync();
    final arabic = keysOf(source, 'ar');
    final english = keysOf(source, 'en');

    expect(arabic, isNotEmpty);
    expect(english.difference(arabic), isEmpty, reason: 'missing in Arabic');
    expect(arabic.difference(english), isEmpty, reason: 'missing in English');
  });
}
