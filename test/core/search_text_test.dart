import 'package:flutter_test/flutter_test.dart';
import 'package:tahseeli/core/utils/search_text.dart';

void main() {
  test('the hamza on the alef does not matter', () {
    expect(searchFold('احمد'), searchFold('أحمد'));
    expect(searchFold('إسلام'), searchFold('اسلام'));
    expect(searchFold('آدم'), searchFold('ادم'));
  });

  test('alef maqsura and ya match each other', () {
    expect(searchFold('على'), searchFold('علي'));
    expect(searchFold('مصطفى'), searchFold('مصطفي'));
  });

  test('a standalone hamza does not matter', () {
    expect(searchFold('شيء'), searchFold('شئ'));
    expect(searchFold('سماء'), searchFold('سما'));
    expect(searchFold('مسؤول'), searchFold('مسوول'));
  });

  test('ta marbuta and ha match each other', () {
    expect(searchFold('فاطمة'), searchFold('فاطمه'));
  });

  test('short vowels and tatweel are ignored', () {
    expect(searchFold('مُحَمَّد'), searchFold('محمد'));
    expect(searchFold('محـــمد'), searchFold('محمد'));
  });

  test('latin letters ignore case and extra spaces', () {
    expect(searchFold('  SARAH   M. '), searchFold('sarah m.'));
  });

  test('arabic-indic digits match latin ones', () {
    expect(searchFold('شركة ٢٠٢٤'), searchFold('شركة 2024'));
  });

  test('invisible bidi and zero-width characters are ignored', () {
    expect(searchFold('\u200fأحمد\u200e'), searchFold('أحمد'));
    expect(searchFold('أ\u200cحمد'), searchFold('أحمد'));
  });

  test('a query of only marks folds to empty', () {
    expect(searchFold('ً ٌ'), isEmpty);
    expect(searchFold('   '), isEmpty);
  });

  test('different names stay different', () {
    expect(searchFold('أحمد'), isNot(searchFold('محمد')));
  });
}
