import 'dart:io';

import 'package:flutter_notes_app/app.dart';
import 'package:flutter_notes_app/providers/notes_provider.dart';
import 'package:flutter_notes_app/providers/settings_provider.dart';
import 'package:flutter_notes_app/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('app boots to the notes wall with seed content', (tester) async {
    final dir = Directory.systemTemp.createTempSync('khata_widget_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final storage = StorageService(overrideDir: dir);
    final notes = NotesProvider(storage);
    final settings = SettingsProvider(storage);
    await tester.runAsync(() async {
      await settings.load();
      await notes.load();
    });

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: notes),
          ChangeNotifierProvider.value(value: settings),
        ],
        child: const KhataApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('New note'), findsOneWidget);
    expect(find.textContaining('Welcome to Khata BD'), findsWidgets);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Folders'), findsOneWidget);
    expect(find.text('Insights'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
