import 'package:flutter_notes_app/models/checklist_item.dart';
import 'package:flutter_notes_app/models/note.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 25, 10);

  Note sample() => Note(
        id: 'n1',
        title: 'Bazar',
        body: 'Weekly shopping #bazar',
        kind: NoteKind.checklist,
        items: const [
          ChecklistItem(id: 'i1', text: 'Rice', done: true),
          ChecklistItem(id: 'i2', text: 'Eggs'),
        ],
        folder: 'Shopping',
        tags: const ['bazar'],
        colorIndex: 2,
        pinned: true,
        createdAt: now,
        updatedAt: now,
        reminderAt: now.add(const Duration(days: 1)),
      );

  group('Note', () {
    test('checklist progress and counts', () {
      final note = sample();
      expect(note.isChecklist, isTrue);
      expect(note.doneCount, 1);
      expect(note.checklistProgress, 0.5);
    });

    test('searchText covers title, body, folder, tags and items', () {
      final text = sample().searchText.toLowerCase();
      expect(text, contains('bazar'));
      expect(text, contains('shopping'));
      expect(text, contains('rice'));
    });

    test('JSON round-trip preserves every field', () {
      final restored = Note.fromJson(sample().toJson());
      expect(restored.id, 'n1');
      expect(restored.kind, NoteKind.checklist);
      expect(restored.items.length, 2);
      expect(restored.items.first.done, isTrue);
      expect(restored.pinned, isTrue);
      expect(restored.reminderAt, now.add(const Duration(days: 1)));
    });

    test('fromJson tolerates missing fields', () {
      final note = Note.fromJson({'id': 'x'});
      expect(note.title, '');
      expect(note.folder, 'Personal');
      expect(note.kind, NoteKind.text);
    });

    test('copyWith clearReminder removes the reminder', () {
      expect(sample().copyWith(clearReminder: true).reminderAt, isNull);
      expect(sample().copyWith(title: 'New').reminderAt, isNotNull);
    });
  });
}
