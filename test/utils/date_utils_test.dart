import 'package:flutter_test/flutter_test.dart';
import 'package:muslim_data_flutter/src/utils/date_utils.dart';

/// London in 2026: BST (+1) from 29 March to 25 October, GMT otherwise.
Duration londonOffset(DateTime time) {
  final summer =
      !time.isBefore(DateTime(time.year, 3, 29, 2)) &&
      time.isBefore(DateTime(time.year, 10, 25, 2));
  return Duration(hours: summer ? 1 : 0);
}

/// Sydney in 2026: AEDT (+11) until 5 April and from 4 October, AEST (+10)
/// in between, so its DST falls in January.
Duration sydneyOffset(DateTime time) {
  final summer =
      time.isBefore(DateTime(time.year, 4, 5, 3)) ||
      !time.isBefore(DateTime(time.year, 10, 4, 2));
  return Duration(hours: summer ? 11 : 10);
}

/// Baghdad keeps +3 all year.
Duration baghdadOffset(DateTime time) => const Duration(hours: 3);

void main() {
  test('formatToDbDate formats date to MM-dd', () {
    final date = DateTime(2024, 10, 5);
    expect(date.toDbDate(), '10-05');
  });

  test('formatToDbDate handles edge case for single-digit month and day', () {
    final date = DateTime(2023, 1, 1);
    expect(date.toDbDate(), '01-01');
  });

  group('isDst', () {
    test('is true for a time inside DST', () {
      final time = DateTime(2026, 10, 24, 5, 1);
      expect(time.isDst(offsetOf: londonOffset), isTrue);
    });

    test('is false for a time after DST ends', () {
      final time = DateTime(2026, 10, 26, 5, 4);
      expect(time.isDst(offsetOf: londonOffset), isFalse);
    });

    test('is false for a morning time on the day the clocks go back', () {
      final time = DateTime(2026, 10, 25, 5, 2);
      expect(time.isDst(offsetOf: londonOffset), isFalse);
    });

    test('is true for a morning time on the day the clocks go forward', () {
      final time = DateTime(2026, 3, 29, 5, 2);
      expect(time.isDst(offsetOf: londonOffset), isTrue);
    });

    test('takes the smaller offset as standard in the southern hemisphere', () {
      expect(DateTime(2026, 1, 15, 12).isDst(offsetOf: sydneyOffset), isTrue);
      expect(DateTime(2026, 7, 15, 12).isDst(offsetOf: sydneyOffset), isFalse);
    });

    test('is false all year in a time zone without DST', () {
      expect(DateTime(2026, 1, 15, 12).isDst(offsetOf: baghdadOffset), isFalse);
      expect(DateTime(2026, 7, 15, 12).isDst(offsetOf: baghdadOffset), isFalse);
    });
  });
}
