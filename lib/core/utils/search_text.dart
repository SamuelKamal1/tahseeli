/// Folds a name or a search query so the ways people actually type a word still
/// match each other.
///
/// Arabic gets typed with and without hamza (أحمد / احمد, شيء / شئ), with alef
/// maqsura or ya (على / علي), with ta marbuta or ha (فاطمة / فاطمه) and with or
/// without the short vowels, so both sides of a comparison run through here
/// first. Invisible bidi marks are dropped and Arabic-Indic digits are read as
/// Latin ones. Latin letters are lowercased, so "sarah" finds "Sarah".
///
/// Only the copy used for comparing is folded; the stored and displayed name is
/// never changed.
String searchFold(String value) {
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    if (_isMark(rune)) continue;
    final folded = _foldedLetters[rune];
    if (folded != null) {
      buffer.writeCharCode(folded);
    } else if (rune >= _arabicIndicZero && rune <= _arabicIndicNine) {
      buffer.writeCharCode(rune - _arabicIndicZero + _latinZero);
    } else if (rune >= _extendedArabicIndicZero &&
        rune <= _extendedArabicIndicNine) {
      buffer.writeCharCode(rune - _extendedArabicIndicZero + _latinZero);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString().replaceAll(_spaces, ' ').trim().toLowerCase();
}

const _latinZero = 0x30;
const _arabicIndicZero = 0x0660;
const _arabicIndicNine = 0x0669;
const _extendedArabicIndicZero = 0x06F0;
const _extendedArabicIndicNine = 0x06F9;

final _spaces = RegExp(r'\s+');

/// Letters that people write in more than one shape.
const _foldedLetters = <int, int>{
  0x0622: 0x0627, // آ -> ا
  0x0623: 0x0627, // أ -> ا
  0x0625: 0x0627, // إ -> ا
  0x0671: 0x0627, // ٱ -> ا
  0x0626: 0x064A, // ئ -> ي
  0x0649: 0x064A, // ى -> ي
  0x0624: 0x0648, // ؤ -> و
  0x0629: 0x0647, // ة -> ه
};

/// Marks dropped before comparing: the standalone hamza, tatweel, the short
/// vowels and the invisible bidi and zero-width characters that a keyboard or a
/// copy-paste can leave in the text.
bool _isMark(int rune) =>
    rune == 0x0621 ||
    rune == 0x0640 ||
    (rune >= 0x064B && rune <= 0x065F) ||
    rune == 0x0670 ||
    (rune >= 0x200B && rune <= 0x200F) ||
    rune == 0xFEFF;
