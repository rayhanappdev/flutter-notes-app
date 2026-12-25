import 'dart:io';

import 'package:flutter_notes_app/models/app_settings.dart';
import 'package:flutter_notes_app/models/note.dart';
import 'package:flutter_notes_app/models/note_folder.dart';
import 'package:flutter_notes_app/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;
  late StorageService storage;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('khata_test_');
    storage = StorageService(overrideDir: dir);
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('first launch returns null notes/folders and default settings',
      () async {
    expect(await storage.loadNotes(), isNull);
    expect(await storage.loadFolders(), isNull);
    final settings = await storage.loadSettings();
    expect(settings.layout, NoteLayout.grid);
  });

  test('notes, folders and settings round-trip through disk', () async {
    final now = DateTime(2026, 12, 25);
    await storage.saveNotes([
      Note(
        id: 'a',
        title: 'Hello',
        body: 'World',
        createdAt: now,
        updatedAt: now,
      ),
    ]);
    await storage.saveFolders([const NoteFolder(name: 'Study', iconIndex: 1)]);
    await storage.saveSettings(
      const AppSettings(themeModeIndex: 2, layout: NoteLayout.list),
    );

    final notes = await storage.loadNotes();
    expect(notes, hasLength(1));
    expect(notes!.first.title, 'Hello');
    final folders = await storage.loadFolders();
    expect(folders!.first.name, 'Study');
    final settings = await storage.loadSettings();
    expect(settings.themeModeIndex, 2);
    expect(settings.layout, NoteLayout.list);
  });

  test('corrupt file is treated as empty, not a crash', () async {
    await File('${dir.path}/khata_notes.json').writeAsString('not json{');
    expect(await storage.loadNotes(), isNull);
  });
}
