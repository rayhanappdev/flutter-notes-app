import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/app_settings.dart';
import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/constants.dart';
import '../widgets/empty_state.dart';
import '../widgets/note_card.dart';
import '../widgets/search_field.dart';
import '../widgets/section_header.dart';
import 'editor_screen.dart';

/// Home tab: greeting, search, folder/tag filters and the note wall.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _openEditor(String noteId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EditorScreen(noteId: noteId)),
    );
  }

  void _newNote({NoteKind kind = NoteKind.text}) {
    final provider = context.read<NotesProvider>();
    final note = provider.createNote(
      folder: provider.folderFilter ?? 'Personal',
      kind: kind,
    );
    _openEditor(note.id);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotesProvider>();
    final settings = context.watch<SettingsProvider>().settings;
    final notes = provider.visibleNotes(settings.sort);
    final pinned = notes.where((n) => n.pinned).toList();
    final others = notes.where((n) => !n.pinned).toList();
    final theme = Theme.of(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _newNote(),
        icon: const Icon(Icons.edit_outlined),
        label: const Text('New note'),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$_greeting 👋',
                                style: theme.textTheme.headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              Text(
                                '${AppConstants.appName} · ${provider.stats.total} notes',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'New checklist',
                          icon: const Icon(Icons.checklist),
                          onPressed: () => _newNote(kind: NoteKind.checklist),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SearchField(
                      controller: _search,
                      onChanged: provider.setQuery,
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: provider.folderFilter == null &&
                                provider.tagFilter == null,
                            onSelected: (_) => provider.clearFilters(),
                          ),
                          const SizedBox(width: 8),
                          for (final folder in provider.folders) ...[
                            ChoiceChip(
                              label: Text(
                                '${folder.name} (${provider.countInFolder(folder.name)})',
                              ),
                              selected: provider.folderFilter == folder.name,
                              onSelected: (selected) =>
                                  provider.setFolderFilter(
                                selected ? folder.name : null,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          for (final tag in provider.allTags) ...[
                            ChoiceChip(
                              label: Text('#$tag'),
                              selected: provider.tagFilter == tag,
                              onSelected: (selected) =>
                                  provider.setTagFilter(selected ? tag : null),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!provider.loaded)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (notes.isEmpty)
              SliverFillRemaining(
                child: EmptyState(
                  icon: Icons.note_alt_outlined,
                  title: provider.query.isEmpty
                      ? 'No notes here yet'
                      : 'Nothing matches “${provider.query}”',
                  message: provider.query.isEmpty
                      ? 'Write your first note — ideas, bazar lists, study plans, anything.'
                      : 'Try a different word, folder or #tag.',
                  actionLabel: 'Write a note',
                  onAction: () => _newNote(),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                sliver: SliverList.list(
                  children: [
                    if (pinned.isNotEmpty) ...[
                      SectionHeader(title: 'Pinned', count: pinned.length),
                      _NoteCollection(
                        notes: pinned,
                        layout: settings.layout,
                        showPreview: settings.showPreview,
                        onOpen: _openEditor,
                        onLongPress: _showNoteActions,
                      ),
                    ],
                    if (others.isNotEmpty) ...[
                      SectionHeader(
                        title: pinned.isEmpty ? 'All notes' : 'Others',
                        count: others.length,
                      ),
                      _NoteCollection(
                        notes: others,
                        layout: settings.layout,
                        showPreview: settings.showPreview,
                        onOpen: _openEditor,
                        onLongPress: _showNoteActions,
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showNoteActions(Note note) {
    final provider = context.read<NotesProvider>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                note.pinned ? Icons.push_pin : Icons.push_pin_outlined,
              ),
              title: Text(note.pinned ? 'Unpin note' : 'Pin note'),
              onTap: () {
                provider.togglePin(note.id);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_outlined),
              title: const Text('Duplicate'),
              onTap: () {
                provider.duplicate(note.id);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: const Icon(Icons.archive_outlined),
              title: const Text('Archive'),
              onTap: () {
                provider.archive(note.id);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Move to trash'),
              onTap: () {
                provider.moveToTrash(note.id);
                Navigator.pop(sheetContext);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteCollection extends StatelessWidget {
  const _NoteCollection({
    required this.notes,
    required this.layout,
    required this.showPreview,
    required this.onOpen,
    required this.onLongPress,
  });

  final List<Note> notes;
  final NoteLayout layout;
  final bool showPreview;
  final ValueChanged<String> onOpen;
  final ValueChanged<Note> onLongPress;

  @override
  Widget build(BuildContext context) {
    if (layout == NoteLayout.list) {
      return Column(
        children: [
          for (final note in notes)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: NoteCard(
                note: note,
                showPreview: showPreview,
                onTap: () => onOpen(note.id),
                onLongPress: () => onLongPress(note),
              ),
            ),
        ],
      );
    }
    // Two-column staggered wall: alternate notes into left/right columns.
    final left = <Note>[];
    final right = <Note>[];
    for (var i = 0; i < notes.length; i++) {
      (i.isEven ? left : right).add(notes[i]);
    }
    Widget column(List<Note> columnNotes) => Column(
          children: [
            for (final note in columnNotes)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: NoteCard(
                  note: note,
                  showPreview: showPreview,
                  onTap: () => onOpen(note.id),
                  onLongPress: () => onLongPress(note),
                ),
              ),
          ],
        );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: column(left)),
        const SizedBox(width: 10),
        Expanded(child: column(right)),
      ],
    );
  }
}
