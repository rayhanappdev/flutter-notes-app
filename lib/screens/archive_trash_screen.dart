import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/notes_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/note_card.dart';
import '../widgets/section_header.dart';
import 'editor_screen.dart';

/// Archive + trash management.
class ArchiveTrashScreen extends StatelessWidget {
  const ArchiveTrashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotesProvider>();
    final archived = provider.archivedNotes;
    final trashed = provider.trashedNotes;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Archive & Trash'),
        actions: [
          if (trashed.isNotEmpty)
            TextButton(
              onPressed: () => _confirmEmptyTrash(context),
              child: const Text('Empty trash'),
            ),
        ],
      ),
      body: archived.isEmpty && trashed.isEmpty
          ? const EmptyState(
              icon: Icons.inventory_2_outlined,
              title: 'All clear',
              message: 'Archived and trashed notes will appear here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                if (archived.isNotEmpty) ...[
                  SectionHeader(title: 'Archived', count: archived.length),
                  for (final note in archived)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: NoteCard(
                        note: note,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => EditorScreen(noteId: note.id),
                          ),
                        ),
                        onLongPress: () => provider.unarchive(note.id),
                      ),
                    ),
                  const Text('Long-press an archived note to bring it back.'),
                ],
                if (trashed.isNotEmpty) ...[
                  SectionHeader(title: 'Trash', count: trashed.length),
                  for (final note in trashed)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.delete_outline),
                        title: Text(
                          note.title.isEmpty ? 'Untitled note' : note.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(note.folder),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Restore',
                              icon: const Icon(Icons.restore),
                              onPressed: () =>
                                  provider.restoreFromTrash(note.id),
                            ),
                            IconButton(
                              tooltip: 'Delete forever',
                              icon: const Icon(Icons.delete_forever_outlined),
                              onPressed: () =>
                                  _confirmDeleteForever(context, note.id),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            ),
    );
  }

  Future<void> _confirmEmptyTrash(BuildContext context) async {
    final provider = context.read<NotesProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Empty trash?'),
        content: const Text('All trashed notes will be deleted forever.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Empty trash'),
          ),
        ],
      ),
    );
    if (confirmed == true) provider.emptyTrash();
  }

  Future<void> _confirmDeleteForever(BuildContext context, String id) async {
    final provider = context.read<NotesProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete forever?'),
        content: const Text('This note cannot be recovered.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) provider.deleteForever(id);
  }
}
