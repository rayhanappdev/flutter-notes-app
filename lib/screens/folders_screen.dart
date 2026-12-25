import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/notes_provider.dart';
import '../widgets/empty_state.dart';

const List<IconData> folderIcons = [
  Icons.person_outline,
  Icons.school_outlined,
  Icons.work_outline,
  Icons.lightbulb_outline,
  Icons.shopping_basket_outlined,
  Icons.folder_outlined,
  Icons.favorite_outline,
  Icons.flight_takeoff_outlined,
];

/// Folder management tab.
class FoldersScreen extends StatelessWidget {
  const FoldersScreen({super.key, required this.onOpenFolder});

  final ValueChanged<String> onOpenFolder;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotesProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Folders')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addFolder(context),
        icon: const Icon(Icons.create_new_folder_outlined),
        label: const Text('New folder'),
      ),
      body: provider.folders.isEmpty
          ? const EmptyState(
              icon: Icons.folder_off_outlined,
              title: 'No folders yet',
              message: 'Create folders like Study, Work or Bazar to organise notes.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: provider.folders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final folder = provider.folders[index];
                final count = provider.countInFolder(folder.name);
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(
                        folderIcons[folder.iconIndex % folderIcons.length],
                        color:
                            Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    title: Text(
                      folder.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text('$count ${count == 1 ? 'note' : 'notes'}'),
                    trailing: folder.name == 'Personal'
                        ? const Icon(Icons.chevron_right)
                        : PopupMenuButton<String>(
                            onSelected: (action) {
                              if (action == 'delete') {
                                _confirmDelete(context, folder.name);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete folder'),
                              ),
                            ],
                          ),
                    onTap: () => onOpenFolder(folder.name),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _addFolder(BuildContext context) async {
    final controller = TextEditingController();
    final provider = context.read<NotesProvider>();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New folder'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Folder name'),
          onSubmitted: (value) => Navigator.pop(dialogContext, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (name == null || !context.mounted) return;
    final created = provider.addFolder(name);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          created ? 'Folder “${name.trim()}” created' : 'That folder already exists',
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, String name) async {
    final provider = context.read<NotesProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete “$name”?'),
        content: const Text(
          'Notes inside will move to Personal — nothing will be deleted.',
        ),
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
    if (confirmed == true) provider.deleteFolder(name);
  }
}
