import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/notes_provider.dart';
import 'providers/settings_provider.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  final storage = StorageService();
  final notesProvider = NotesProvider(storage);
  final settingsProvider = SettingsProvider(storage);
  await settingsProvider.load();
  await notesProvider.load();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: notesProvider),
        ChangeNotifierProvider.value(value: settingsProvider),
      ],
      child: const KhataApp(),
    ),
  );
}
