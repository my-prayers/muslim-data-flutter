extension DateUtils on DateTime {
  /// Format date to match the database date style.
  /// Pattern: MM-dd
  String toDbDate() {
    final String month = this.month.toString().padLeft(2, '0');
    final String day = this.day.toString().padLeft(2, '0');
    return '$month-$day';
  }

  /// Whether Daylight Saving Time (DST) is in effect at this time.
  /// [offsetOf] reads a time's UTC offset; it defaults to the device's time
  /// zone, and tests pass their own so they don't depend on it.
  bool isDst({Duration Function(DateTime time) offsetOf = _deviceOffset}) {
    final januaryOffset = offsetOf(DateTime(year, 1, 15));
    final julyOffset = offsetOf(DateTime(year, 7, 15));

    // The smaller offset is the standard offset (non-DST)
    final standardOffset = januaryOffset < julyOffset
        ? januaryOffset
        : julyOffset;

    return offsetOf(this) > standardOffset;
  }
}

Duration _deviceOffset(DateTime time) => time.timeZoneOffset;
