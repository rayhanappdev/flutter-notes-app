import '../models/note.dart';
import '../utils/formatters.dart';

/// Turns notes into shareable Markdown / plain text.
class ExportService {
  ExportService._();

  static String noteToMarkdown(Note note) {
    final buffer = StringBuffer()
      ..writeln('# ${note.title.isEmpty ? 'Untitled note' : note.title}')
      ..writeln()
      ..writeln(
        '_Folder: ${note.folder} · Updated ${Formatters.dateTime(note.updatedAt)}_',
      );
    if (note.tags.isNotEmpty) {
      buffer.writeln('_Tags: ${note.tags.map((t) => '#$t').join(' ')}_');
    }
    buffer.writeln();
    if (note.isChecklist) {
      for (final item in note.items) {
        buffer.writeln('- [${item.done ? 'x' : ' '}] ${item.text}');
      }
    } else {
      buffer.writeln(note.body);
    }
    return buffer.toString().trimRight();
  }

  static String allToMarkdown(List<Note> notes) {
    final visible = notes.where((n) => !n.trashed).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    if (visible.isEmpty) return '# Khata BD export\n\n_No notes yet._';
    return visible.map(noteToMarkdown).join('\n\n---\n\n');
  }
}
