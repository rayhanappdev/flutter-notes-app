/// Aggregated numbers shown on the Insights tab.
class NoteStats {
  const NoteStats({
    required this.total,
    required this.pinned,
    required this.archived,
    required this.trashed,
    required this.checklists,
    required this.completedItems,
    required this.totalItems,
    required this.totalWords,
    required this.folderCounts,
    required this.tagCounts,
    required this.createdThisWeek,
  });

  final int total;
  final int pinned;
  final int archived;
  final int trashed;
  final int checklists;
  final int completedItems;
  final int totalItems;
  final int totalWords;
  final Map<String, int> folderCounts;
  final Map<String, int> tagCounts;
  final int createdThisWeek;

  double get checklistCompletion =>
      totalItems == 0 ? 0 : completedItems / totalItems;

  String? get topFolder {
    if (folderCounts.isEmpty) return null;
    final entries = folderCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.first.key;
  }

  String? get topTag {
    if (tagCounts.isEmpty) return null;
    final entries = tagCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.first.key;
  }
}
