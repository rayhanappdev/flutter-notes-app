import 'dart:io';

import 'package:flutter_notes_app/models/app_settings.dart';
import 'package:flutter_notes_app/models/note.dart';
import 'package:flutter_notes_app/providers/notes_provider.dart';
import 'package:flutter_notes_app/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  late NotesProvider provider;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('khata_provider_');
    provider = NotesProvider(StorageService(overrideDir: dir));
    await provider.load();
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('first launch seeds sample notes and folders', () {
    expect(provider.loaded, isTrue);
    expect(provider.allNotes, isNotEmpty);
    expect(provider.folders.map((f) => f.name), contains('Study'));
  });

  test('create, update and hashtag extraction', () {
    final note = provider.createNote(folder: 'Study');
    provider.updateNote(
      note.copyWith(title: 'Physics', body: 'Chapter 3 #exam #important'),
    );
    final saved = provider.noteById(note.id)!;
    expect(saved.title, 'Physics');
    expect(saved.tags, containsAll(['exam', 'important']));
  });

  test('search and folder filters narrow visible notes', () {
    provider.setQuery('bazar');
    final results = provider.visibleNotes(NoteSort.pinnedFirst);
    expect(results, isNotEmpty);
    expect(
      results.every((n) => n.searchText.toLowerCase().contains('bazar')),
      isTrue,
    );
    provider.clearFilters();
    provider.setFolderFilter('Study');
    expect(
      provider
          .visibleNotes(NoteSort.updatedDesc)
          .every((n) => n.folder == 'Study'),
      isTrue,
    );
  });

  test('pin, archive, trash and restore lifecycle', () {
    final note = provider.createNote();
    provider.togglePin(note.id);
    expect(provider.noteById(note.id)!.pinned, isTrue);
    provider.archive(note.id);
    expect(provider.archivedNotes.map((n) => n.id), contains(note.id));
    provider.unarchive(note.id);
    provider.moveToTrash(note.id);
    expect(provider.trashedNotes.map((n) => n.id), contains(note.id));
    provider.restoreFromTrash(note.id);
    expect(provider.noteById(note.id)!.trashed, isFalse);
    provider.moveToTrash(note.id);
    provider.emptyTrash();
    expect(provider.noteById(note.id), isNull);
  });

  test('duplicate copies content with a new id', () {
    final original = provider.allNotes.first;
    final before = provider.allNotes.length;
    provider.duplicate(original.id);
    expect(provider.allNotes.length, before + 1);
    final copy = provider.allNotes.first;
    expect(copy.id, isNot(original.id));
    expect(copy.body, original.body);
  });

  test('checklist item toggling updates progress', () {
    final checklist =
        provider.allNotes.firstWhere((n) => n.kind == NoteKind.checklist);
    final item = checklist.items.firstWhere((i) => !i.done);
    provider.toggleChecklistItem(checklist.id, item.id);
    final updated = provider.noteById(checklist.id)!;
    expect(updated.doneCount, checklist.doneCount + 1);
  });

  test('folder add/delete moves notes to Personal', () {
    expect(provider.addFolder('Travel'), isTrue);
    expect(provider.addFolder('travel'), isFalse); // duplicate, any case
    final note = provider.createNote(folder: 'Travel');
    provider.deleteFolder('Travel');
    expect(provider.noteById(note.id)!.folder, 'Personal');
  });

  test('stats aggregate folders, tags and words', () {
    final stats = provider.stats;
    expect(stats.total, provider.allNotes.length);
    expect(stats.totalWords, greaterThan(0));
    expect(stats.folderCounts, isNotEmpty);
    expect(stats.checklistCompletion, inInclusiveRange(0, 1));
  });

  test('notes persist across provider instances', () async {
    final note = provider.createNote();
    provider.updateNote(note.copyWith(title: 'Persisted'));
    // Give the async save a chance to land.
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final reloaded = NotesProvider(StorageService(overrideDir: dir));
    await reloaded.load();
    expect(reloaded.noteById(note.id)?.title, 'Persisted');
  });
}
