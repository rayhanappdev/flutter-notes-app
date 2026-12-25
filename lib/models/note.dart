import 'checklist_item.dart';

enum NoteKind { text, checklist }

/// A single note in Khata BD.
class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.kind = NoteKind.text,
    this.items = const [],
    this.folder = 'Personal',
    this.tags = const [],
    this.colorIndex = 0,
    this.pinned = false,
    this.archived = false,
    this.trashed = false,
    this.reminderAt,
  });

  final String id;
  final String title;
  final String body;
  final NoteKind kind;
  final List<ChecklistItem> items;
  final String folder;
  final List<String> tags;
  final int colorIndex;
  final bool pinned;
  final bool archived;
  final bool trashed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? reminderAt;

  bool get isChecklist => kind == NoteKind.checklist;
  int get doneCount => items.where((i) => i.done).length;
  double get checklistProgress =>
      items.isEmpty ? 0 : doneCount / items.length;
  bool get hasReminder => reminderAt != null;
  bool get reminderDue =>
      reminderAt != null && reminderAt!.isBefore(DateTime.now()) && !trashed;

  String get searchText => [
        title,
        body,
        folder,
        tags.join(' '),
        items.map((i) => i.text).join(' '),
      ].join(' ');

  Note copyWith({
    String? title,
    String? body,
    NoteKind? kind,
    List<ChecklistItem>? items,
    String? folder,
    List<String>? tags,
    int? colorIndex,
    bool? pinned,
    bool? archived,
    bool? trashed,
    DateTime? updatedAt,
    DateTime? reminderAt,
    bool clearReminder = false,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      kind: kind ?? this.kind,
      items: items ?? this.items,
      folder: folder ?? this.folder,
      tags: tags ?? this.tags,
      colorIndex: colorIndex ?? this.colorIndex,
      pinned: pinned ?? this.pinned,
      archived: archived ?? this.archived,
      trashed: trashed ?? this.trashed,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      reminderAt: clearReminder ? null : (reminderAt ?? this.reminderAt),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'kind': kind.name,
        'items': items.map((i) => i.toJson()).toList(),
        'folder': folder,
        'tags': tags,
        'colorIndex': colorIndex,
        'pinned': pinned,
        'archived': archived,
        'trashed': trashed,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'reminderAt': reminderAt?.toIso8601String(),
      };

  factory Note.fromJson(Map<String, dynamic> json) {
    DateTime parse(Object? value, DateTime fallback) =>
        value is String ? (DateTime.tryParse(value) ?? fallback) : fallback;
    final now = DateTime.now();
    return Note(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      kind: json['kind'] == 'checklist' ? NoteKind.checklist : NoteKind.text,
      items: (json['items'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(ChecklistItem.fromJson)
          .toList(),
      folder: json['folder'] as String? ?? 'Personal',
      tags: (json['tags'] as List<dynamic>? ?? [])
          .whereType<String>()
          .toList(),
      colorIndex: json['colorIndex'] as int? ?? 0,
      pinned: json['pinned'] as bool? ?? false,
      archived: json['archived'] as bool? ?? false,
      trashed: json['trashed'] as bool? ?? false,
      createdAt: parse(json['createdAt'], now),
      updatedAt: parse(json['updatedAt'], now),
      reminderAt: json['reminderAt'] is String
          ? DateTime.tryParse(json['reminderAt'] as String)
          : null,
    );
  }
}
