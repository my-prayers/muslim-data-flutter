import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_data_flutter/src/utils/search_text.dart';

void main() {
  group('SearchText Extension', () {
    test(
      'straightenApostrophes should turn every kind into a straight one',
      () {
        for (final apostrophe in ["'", '’', '‘', 'ʼ', '`', '´']) {
          expect('du${apostrophe}a'.straightenApostrophes(), "du'a");
        }
      },
    );

    test('straightenApostrophes should leave other text as it is', () {
      expect('Hewlêr "یەک" 100%'.straightenApostrophes(), 'Hewlêr "یەک" 100%');
    });

    test('containsText should ignore the case of any alphabet', () {
      expect("Ду'а за пророка".containsText("ду'а"), isTrue);
      expect('Morning'.containsText('MORN'), isTrue);
    });

    test('containsText should treat every kind of apostrophe the same', () {
      expect('for Allah’s sake'.containsText("allah's"), isTrue);
      expect("du'a".containsText('du’a'), isTrue);
    });

    test('containsText should be false when the text is missing', () {
      expect('Morning'.containsText('evening'), isFalse);
    });

    test('escapeLike should escape the wildcards and the escape character', () {
      expect(r'100%_a\b'.escapeLike(), r'100\%\_a\\b');
    });

    test('escapeLike should leave other text as it is', () {
      expect("Sana'a".escapeLike(), "Sana'a");
    });
  });
}
