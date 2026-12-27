extension SearchText on String {
  /// Replaces every kind of apostrophe with the straight one, because phone
  /// keyboards often type a curly one and the database itself mixes them.
  String straightenApostrophes() => replaceAll(RegExp('[’‘ʼ`´]'), "'");

  /// Escapes the wildcards of a `LIKE` that has `ESCAPE '\'`, so they match
  /// literally.
  String escapeLike() =>
      replaceAllMapped(RegExp(r'[\\%_]'), (match) => '\\${match[0]}');
}
