import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';
import '../models/checklist_item.dart';
import '../models/note.dart';
import '../models/note_folder.dart';
import '../models/note_stats.dart';
import '../services/seed_data.dart';
import '../services/storage_service.dart';
import '../utils/text_utils.dart';

/// Central state for notes and folders.
class NotesProvider extends ChangeNotifier {
  NotesProvider(this._storage);

  final StorageService _storage;

  List<Note> _notes = [];
  List<NoteFolder> _folders = [];
  bool _loaded = false;
  String _query = '';
  String? _folderFilter;
  String? _tagFilter;

  bool get loaded => _loaded;
  List<Note> get allNotes => List.unmodifiable(_notes);
  List<NoteFolder> get folders => List.unmodifiable(_folders);
  String get query => _query;
  String? get folderFilter => _folderFilter;
  String? get tagFilter => _tagFilter;

  List<String> get allTags {
    final tags = <String>{};
    for (final note in _notes.where((n) => !n.trashed)) {
      tags.addAll(note.tags);
    }
    return tags.toList()..sort();
  }

  Future<void> load() async {
    final storedNotes = await _storage.loadNotes();
    final storedFolders = await _storage.loadFolders();
    if (storedNotes == null) {
      _notes = SeedData.notes();
      _folders = SeedData.folders();
      await _persistNotes();
      await _persistFolders();
    } else {
      _notes = storedNotes;
      _folders = storedFolders ?? SeedData.folders();
    }
    _loaded = true;
    notifyListeners();
  }

  // ---- filtering -------------------------------------------------------

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void setFolderFilter(String? folder) {
    _folderFilter = folder;
    notifyListeners();
  }

  void setTagFilter(String? tag) {
    _tagFilter = tag;
    notifyListeners();
  }

  void clearFilters() {
    _query = '';
    _folderFilter = null;
    _tagFilter = null;
    notifyListeners();
  }

  List<Note> visibleNotes(NoteSort sort) {
    final result = _notes.where((note) {
      if (note.trashed || note.archived) return false;
      if (_folderFilter != null && note.folder != _folderFilter) return false;
      if (_tagFilter != null && !note.tags.contains(_tagFilter)) return false;
      return TextUtils.matchesQuery(note.searchText, _query);
    }).toList();
    _applySort(result, sort);
    return result;
  }

  List<Note> get archivedNotes =>
      _notes.where((n) => n.archived && !n.trashed).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  List<Note> get trashedNotes =>
      _notes.where((n) => n.trashed).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  void _applySort(List<Note> notes, NoteSort sort) {
    switch (sort) {
      case NoteSort.updatedDesc:
        notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case NoteSort.createdDesc:
        notes.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case NoteSort.titleAsc:
        notes.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
      case NoteSort.pinnedFirst:
        notes.sort((a, b) {
          if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
          return b.updatedAt.compareTo(a.updatedAt);
        });
    }
  }

  int countInFolder(String folder) => _notes
      .where((n) => n.folder == folder && !n.trashed && !n.archived)
      .length;

  // ---- note CRUD -------------------------------------------------------

  Note createNote({
    String folder = 'Personal',
    NoteKind kind = NoteKind.text,
  }) {
    final now = DateTime.now();
    final note = Note(
      id: 'note-${now.microsecondsSinceEpoch}',
      title: '',
      body: '',
      kind: kind,
      items: kind == NoteKind.checklist
          ? [ChecklistItem(id: 'item-${now.microsecondsSinceEpoch}', text: '')]
          : const [],
      folder: folder,
      createdAt: now,
      updatedAt: now,
    );
    _notes = [note, ..._notes];
    notifyListeners();
    _persistNotes();
    return note;
  }

  void updateNote(Note note) {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index == -1) return;
    final mergedTags = {...note.tags, ...TextUtils.extractTags(note.body)}
        .toList()
      ..sort();
    _notes[index] =
        note.copyWith(tags: mergedTags, updatedAt: DateTime.now());
    notifyListeners();
    _persistNotes();
  }

  Note? noteById(String id) {
    for (final note in _notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  void _mutate(String id, Note Function(Note) change) {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index == -1) return;
    _notes[index] = change(_notes[index]).copyWith(updatedAt: DateTime.now());
    notifyListeners();
    _persistNotes();
  }

  void togglePin(String id) =>
      _mutate(id, (n) => n.copyWith(pinned: !n.pinned));
  void archive(String id) => _mutate(id, (n) => n.copyWith(archived: true));
  void unarchive(String id) =>
      _mutate(id, (n) => n.copyWith(archived: false));
  void moveToTrash(String id) =>
      _mutate(id, (n) => n.copyWith(trashed: true, pinned: false));
  void restoreFromTrash(String id) =>
      _mutate(id, (n) => n.copyWith(trashed: false));

  void deleteForever(String id) {
    _notes = _notes.where((n) => n.id != id).toList();
    notifyListeners();
    _persistNotes();
  }

  void emptyTrash() {
    _notes = _notes.where((n) => !n.trashed).toList();
    notifyListeners();
    _persistNotes();
  }

  void duplicate(String id) {
    final original = noteById(id);
    if (original == null) return;
    final now = DateTime.now();
    final copy = Note(
      id: 'note-${now.microsecondsSinceEpoch}',
      title: original.title.isEmpty ? '' : '${original.title} (copy)',
      body: original.body,
      kind: original.kind,
      items: [
        for (var i = 0; i < original.items.length; i++)
          ChecklistItem(
            id: 'item-${now.microsecondsSinceEpoch}-$i',
            text: original.items[i].text,
            done: original.items[i].done,
          ),
      ],
      folder: original.folder,
      tags: List.of(original.tags),
      colorIndex: original.colorIndex,
      createdAt: now,
      updatedAt: now,
    );
    _notes = [copy, ..._notes];
    notifyListeners();
    _persistNotes();
  }

  void toggleChecklistItem(String noteId, String itemId) {
    _mutate(noteId, (note) {
      return note.copyWith(
        items: [
          for (final item in note.items)
            if (item.id == itemId)
              item.copyWith(done: !item.done)
            else
              item,
        ],
      );
    });
  }

  // ---- folders ---------------------------------------------------------

  bool addFolder(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;
    if (_folders.any((f) => f.name.toLowerCase() == trimmed.toLowerCase())) {
      return false;
    }
    _folders = [..._folders, NoteFolder(name: trimmed, iconIndex: _folders.length)];
    notifyListeners();
    _persistFolders();
    return true;
  }

  /// Deletes a folder; its notes move to Personal so nothing is lost.
  void deleteFolder(String name) {
    _folders = _folders.where((f) => f.name != name).toList();
    _notes = [
      for (final note in _notes)
        if (note.folder == name) note.copyWith(folder: 'Personal') else note,
    ];
    if (_folderFilter == name) _folderFilter = null;
    notifyListeners();
    _persistFolders();
    _persistNotes();
  }

  // ---- stats -----------------------------------------------------------

  NoteStats get stats {
    final active = _notes.where((n) => !n.trashed).toList();
    final folderCounts = <String, int>{};
    final tagCounts = <String, int>{};
    var words = 0;
    var completed = 0;
    var totalItems = 0;
    final weekAgo = DateTime.now().subtract(const Duration(days: 7));
    for (final note in active) {
      folderCounts[note.folder] = (folderCounts[note.folder] ?? 0) + 1;
      for (final tag in note.tags) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }
      words += TextUtils.wordCount('${note.title} ${note.body}');
      completed += note.doneCount;
      totalItems += note.items.length;
    }
    return NoteStats(
      total: active.length,
      pinned: active.where((n) => n.pinned).length,
      archived: active.where((n) => n.archived).length,
      trashed: _notes.where((n) => n.trashed).length,
      checklists: active.where((n) => n.isChecklist).length,
      completedItems: completed,
      totalItems: totalItems,
      totalWords: words,
      folderCounts: folderCounts,
      tagCounts: tagCounts,
      createdThisWeek: active.where((n) => n.createdAt.isAfter(weekAgo)).length,
    );
  }

  Future<void> _persistNotes() async {
    try {
      await _storage.saveNotes(_notes);
    } catch (error) {
      debugPrint('Khata BD: could not save notes: $error');
    }
  }

  Future<void> _persistFolders() async {
    try {
      await _storage.saveFolders(_folders);
    } catch (error) {
      debugPrint('Khata BD: could not save folders: $error');
    }
  }
}
