import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_settings.dart';
import '../providers/notes_provider.dart';
import '../providers/settings_provider.dart';
import '../services/export_service.dart';
import '../utils/constants.dart';
import '../widgets/section_header.dart';
import 'archive_trash_screen.dart';

/// Appearance, layout, sorting, export and about.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final settings = settingsProvider.settings;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const SectionHeader(title: 'Appearance'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Theme'),
                  const SizedBox(height: 10),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(
                        value: 0,
                        icon: Icon(Icons.brightness_auto_outlined),
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: 1,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: 2,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('Dark'),
                      ),
                    ],
                    selected: {settings.themeModeIndex},
                    onSelectionChanged: (selection) =>
                        settingsProvider.setThemeModeIndex(selection.first),
                  ),
                  const SizedBox(height: 18),
                  const Text('Note layout'),
                  const SizedBox(height: 10),
                  SegmentedButton<NoteLayout>(
                    segments: const [
                      ButtonSegment(
                        value: NoteLayout.grid,
                        icon: Icon(Icons.grid_view_outlined),
                        label: Text('Grid'),
                      ),
                      ButtonSegment(
                        value: NoteLayout.list,
                        icon: Icon(Icons.view_list_outlined),
                        label: Text('List'),
                      ),
                    ],
                    selected: {settings.layout},
                    onSelectionChanged: (selection) =>
                        settingsProvider.setLayout(selection.first),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show note preview'),
                    subtitle: const Text('Body text on note cards'),
                    value: settings.showPreview,
                    onChanged: settingsProvider.setShowPreview,
                  ),
                ],
              ),
            ),
          ),
          const SectionHeader(title: 'Sorting'),
          Card(
            child: Column(
              children: [
                for (final sort in NoteSort.values)
                  RadioListTile<NoteSort>(
                    title: Text(_sortLabel(sort)),
                    value: sort,
                    // ignore: deprecated_member_use
                    groupValue: settings.sort,
                    // ignore: deprecated_member_use
                    onChanged: (value) {
                      if (value != null) settingsProvider.setSort(value);
                    },
                  ),
              ],
            ),
          ),
          const SectionHeader(title: 'Data'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: const Text('Archive & trash'),
                  subtitle: const Text('Restore or permanently delete notes'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ArchiveTrashScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.ios_share_outlined),
                  title: const Text('Export all notes'),
                  subtitle: const Text('Copy everything as Markdown'),
                  onTap: () {
                    final notes = context.read<NotesProvider>().allNotes;
                    Clipboard.setData(
                      ClipboardData(text: ExportService.allToMarkdown(notes)),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('All notes copied as Markdown'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SectionHeader(title: 'About'),
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.menu_book)),
              title: const Text('${AppConstants.appName} ${AppConstants.version}'),
              subtitle: const Text(
                '${AppConstants.appTagline}\nMade by ${AppConstants.author} · '
                'Notes stay on this device.',
              ),
              isThreeLine: true,
            ),
          ),
        ],
      ),
    );
  }

  String _sortLabel(NoteSort sort) => switch (sort) {
        NoteSort.pinnedFirst => 'Pinned first, then newest',
        NoteSort.updatedDesc => 'Recently edited',
        NoteSort.createdDesc => 'Recently created',
        NoteSort.titleAsc => 'Title A–Z',
      };
}
