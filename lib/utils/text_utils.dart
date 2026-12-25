/// Pure text helpers used by the editor, search and insights.
class TextUtils {
  TextUtils._();

  static int wordCount(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).length;
  }

  static int characterCount(String text) => text.length;

  /// Estimated reading time in minutes (200 words per minute, min 1 when
  /// there is any text).
  static int readingMinutes(String text) {
    final words = wordCount(text);
    if (words == 0) return 0;
    final minutes = (words / 200).ceil();
    return minutes < 1 ? 1 : minutes;
  }

  /// Extract `#hashtags` from free text, lower-cased and de-duplicated.
  static List<String> extractTags(String text) {
    final matches = RegExp(r'#([\p{L}\p{N}_-]+)', unicode: true)
        .allMatches(text)
        .map((m) => m.group(1)!.toLowerCase())
        .toSet()
        .toList();
    matches.sort();
    return matches;
  }

  /// Normalise a user-typed tag: trim, drop a leading `#`, lower-case.
  static String normaliseTag(String raw) {
    var tag = raw.trim();
    if (tag.startsWith('#')) tag = tag.substring(1);
    return tag.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '-');
  }

  static String preview(String text, {int maxChars = 140}) {
    final flat = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (flat.length <= maxChars) return flat;
    return '${flat.substring(0, maxChars).trimRight()}…';
  }

  static bool matchesQuery(String haystack, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return haystack.toLowerCase().contains(q);
  }
}
