String timeAgo(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inSeconds < 60) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes} min ago';
  if (d.inHours < 24) {
    final h = d.inHours;
    return '$h ${h == 1 ? 'hour' : 'hours'} ago';
  }
  if (d.inDays < 30) {
    final n = d.inDays;
    return '$n ${n == 1 ? 'day' : 'days'} ago';
  }
  final m = d.inDays ~/ 30;
  return '$m ${m == 1 ? 'month' : 'months'} ago';
}

String sizeLabel(int bytes) {
  if (bytes < 1024) return '$bytes B';
  return '${(bytes / 1024).toStringAsFixed(1)} KB';
}

String slug(String title) {
  final s = title
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return s.isEmpty ? 'document' : s;
}
