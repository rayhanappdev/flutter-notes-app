import '../models/checklist_item.dart';
import '../models/note.dart';
import '../models/note_folder.dart';
import '../utils/constants.dart';

/// Friendly starter content for the very first launch, clearly sample data
/// the user can edit or delete.
class SeedData {
  SeedData._();

  static List<NoteFolder> folders() => [
        for (var i = 0; i < AppConstants.defaultFolders.length; i++)
          NoteFolder(name: AppConstants.defaultFolders[i], iconIndex: i),
      ];

  static List<Note> notes({DateTime? now}) {
    final base = now ?? DateTime.now();
    DateTime ago(Duration d) => base.subtract(d);
    return [
      Note(
        id: 'seed-welcome',
        title: 'Welcome to Khata BD 📒',
        body:
            'This is your smart notebook. Tap + to write a note, long-press a '
            'card to pin or archive it, and use folders + #tags to stay '
            'organised. Everything is stored on this device.',
        folder: 'Personal',
        tags: const ['important'],
        colorIndex: 1,
        pinned: true,
        createdAt: ago(const Duration(hours: 5)),
        updatedAt: ago(const Duration(hours: 5)),
      ),
      Note(
        id: 'seed-bazar',
        title: 'Friday bazar list',
        body: '',
        kind: NoteKind.checklist,
        items: const [
          ChecklistItem(id: 'b1', text: 'Rice 5 kg', done: true),
          ChecklistItem(id: 'b2', text: 'Eggs 1 dozen'),
          ChecklistItem(id: 'b3', text: 'Chicken 1 kg'),
          ChecklistItem(id: 'b4', text: 'Onion, potato, green chilli'),
          ChecklistItem(id: 'b5', text: 'Milk 1 litre'),
        ],
        folder: 'Shopping',
        tags: const ['bazar'],
        colorIndex: 2,
        createdAt: ago(const Duration(hours: 26)),
        updatedAt: ago(const Duration(hours: 3)),
      ),
      Note(
        id: 'seed-study',
        title: 'Exam revision plan',
        body:
            'Revise chapter summaries every morning, solve two previous '
            'question sets, and keep formulas on one page. #exam',
        folder: 'Study',
        tags: const ['exam', 'important'],
        colorIndex: 3,
        createdAt: ago(const Duration(days: 2)),
        updatedAt: ago(const Duration(days: 1)),
      ),
      Note(
        id: 'seed-idea',
        title: 'App idea: bus tracker for Dhaka',
        body:
            'Live bus positions on a map, route search in Bangla, and fare '
            'estimate. Start with Mirpur–Motijheel route. #idea #project',
        folder: 'Ideas',
        tags: const ['idea', 'project'],
        colorIndex: 5,
        createdAt: ago(const Duration(days: 3)),
        updatedAt: ago(const Duration(days: 3)),
      ),
    ];
  }
}
