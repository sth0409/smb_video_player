int naturalCompare(String a, String b) {
  final aa = _tokenize(a.toLowerCase());
  final bb = _tokenize(b.toLowerCase());
  final maxLength = aa.length > bb.length ? aa.length : bb.length;

  for (var i = 0; i < maxLength; i++) {
    if (i >= aa.length) return -1;
    if (i >= bb.length) return 1;

    final left = aa[i];
    final right = bb[i];
    if (left is int && right is int) {
      final c = left.compareTo(right);
      if (c != 0) return c;
      continue;
    }

    final c = left.toString().compareTo(right.toString());
    if (c != 0) return c;
  }
  return 0;
}

List<Object> _tokenize(String value) {
  final result = <Object>[];
  final regex = RegExp(r'\d+|\D+');
  for (final match in regex.allMatches(value)) {
    final token = match.group(0)!;
    result.add(int.tryParse(token) ?? token);
  }
  return result;
}
