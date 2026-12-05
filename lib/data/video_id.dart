final List<RegExp> _idPatterns = [
  RegExp(r'[?&]v=([^&#]+)'),
  RegExp(r'youtu\.be/([^?&#/]+)'),
  RegExp(r'/shorts/([^?&#/]+)'),
  RegExp(r'/embed/([^?&#/]+)'),
  RegExp(r'/live/([^?&#/]+)'),
];

/// Extracts the YouTube video id from [url], falling back to the URL itself.
String videoIdFromUrl(String url) {
  for (final pattern in _idPatterns) {
    final match = pattern.firstMatch(url);
    if (match != null) {
      final id = match.group(1);
      if (id != null && id.isNotEmpty) return id;
    }
  }
  return url;
}
