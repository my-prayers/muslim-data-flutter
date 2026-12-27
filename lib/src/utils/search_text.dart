extension SearchText on String {
  /// Replaces every kind of apostrophe with the straight one, because phone
  /// keyboards often type a curly one and the database itself mixes them.
  String straightenApostrophes() => replaceAll(RegExp('[’‘ʼ`´]'), "'");

  /// Whether it contains [text], whatever the letter case of any alphabet and
  /// the kind of apostrophe.
  bool containsText(String text) => straightenApostrophes()
      .toLowerCase()
      .contains(text.straightenApostrophes().toLowerCase());

  /// Escapes the wildcards of a `LIKE` that has `ESCAPE '\'`, so they match
  /// literally.
  String escapeLike() =>
      replaceAllMapped(RegExp(r'[\\%_]'), (match) => '\\${match[0]}');
}
