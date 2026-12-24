/// Pure-Dart local search helper supporting case-insensitive multi-word
/// matching across skill names, categories, provider names, and metadata.
abstract final class LocalSearchMatcher {
  static bool matches(String query, Iterable<String> fields) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;

    final tokens = normalized.split(RegExp(r'\s+'));
    final haystack = fields.join(' ').toLowerCase();
    return tokens.every(haystack.contains);
  }
}
