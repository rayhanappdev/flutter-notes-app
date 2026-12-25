import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/app_settings.dart';
import '../models/note.dart';
import '../models/note_folder.dart';
import '../utils/constants.dart';

/// JSON-file persistence in the app documents directory.
///
/// Writes are atomic (write to a temp file, then rename) so a crash mid-save
/// cannot corrupt the user's notes. An [overrideDir] can be injected in
/// tests.
class StorageService {
  StorageService({this._overrideDir});

  final Directory? _overrideDir;
  Directory? _dir;

  Future<Directory> _baseDir() async {
    if (_dir != null) return _dir!;
    final dir = _overrideDir ?? await getApplicationDocumentsDirectory();
    if (!await dir.exists()) await dir.create(recursive: true);
    _dir = dir;
    return dir;
  }

  Future<File> _file(String name) async =>
      File('${(await _baseDir()).path}/$name');

  Future<Object?> _readJson(String name) async {
    final file = await _file(name);
    if (!await file.exists()) return null;
    try {
      return jsonDecode(await file.readAsString());
    } on FormatException {
      return null;
    }
  }

  /// Writes to the same file are queued so rapid autosaves cannot race
  /// each other on the temp file; the last queued write wins.
  final Map<String, Future<void>> _writeQueue = {};

  Future<void> _writeJson(String name, Object value) {
    final previous = _writeQueue[name] ?? Future<void>.value();
    final next = previous.then((_) async {
      final file = await _file(name);
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(jsonEncode(value), flush: true);
      await tmp.rename(file.path);
    });
    // Keep the queue alive even if one write fails.
    _writeQueue[name] = next.catchError((_) {});
    return next;
  }

  /// Returns null when no notes file exists yet (first launch).
  Future<List<Note>?> loadNotes() async {
    final raw = await _readJson(AppConstants.notesFile);
    if (raw is! List) return null;
    return raw
        .whereType<Map<String, dynamic>>()
        .map(Note.fromJson)
        .toList();
  }

  Future<void> saveNotes(List<Note> notes) =>
      _writeJson(AppConstants.notesFile, notes.map((n) => n.toJson()).toList());

  Future<List<NoteFolder>?> loadFolders() async {
    final raw = await _readJson(AppConstants.foldersFile);
    if (raw is! List) return null;
    return raw
        .whereType<Map<String, dynamic>>()
        .map(NoteFolder.fromJson)
        .toList();
  }

  Future<void> saveFolders(List<NoteFolder> folders) => _writeJson(
        AppConstants.foldersFile,
        folders.map((f) => f.toJson()).toList(),
      );

  Future<AppSettings> loadSettings() async {
    final raw = await _readJson(AppConstants.settingsFile);
    if (raw is Map<String, dynamic>) return AppSettings.fromJson(raw);
    return const AppSettings();
  }

  Future<void> saveSettings(AppSettings settings) =>
      _writeJson(AppConstants.settingsFile, settings.toJson());
}
