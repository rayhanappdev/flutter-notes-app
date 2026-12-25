import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/checklist_item.dart';
import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../services/export_service.dart';
import '../theme/app_colors.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../utils/text_utils.dart';
import '../widgets/checklist_editor.dart';
import '../widgets/color_picker_row.dart';
import '../widgets/tag_chip.dart';

/// Full-screen note editor with autosave on every change.
class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key, required this.noteId});

  final String noteId;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  final TextEditingController _tagInput = TextEditingController();
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    final note = context.read<NotesProvider>().noteById(widget.noteId);
    _title = TextEditingController(text: note?.title ?? '');
    _body = TextEditingController(text: note?.body ?? '');
    _initialised = true;
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _tagInput.dispose();
    super.dispose();
  }

  void _save(Note note, {List<ChecklistItem>? items}) {
    context.read<NotesProvider>().updateNote(
          note.copyWith(
            title: _title.text,
            body: _body.text,
            items: items ?? note.items,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotesProvider>();
    final note = provider.noteById(widget.noteId);
    if (note == null) {
      return const Scaffold(body: Center(child: Text('Note not found')));
    }
    final theme = Theme.of(context);
    final words = TextUtils.wordCount('${_title.text} ${_body.text}');
    return Scaffold(
      backgroundColor: AppColors.noteColor(note.colorIndex, theme.brightness),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: note.pinned ? 'Unpin' : 'Pin',
            icon: Icon(note.pinned ? Icons.push_pin : Icons.push_pin_outlined),
            onPressed: () => provider.togglePin(note.id),
          ),
          IconButton(
            tooltip: 'Reminder',
            icon: Icon(note.hasReminder ? Icons.alarm_on : Icons.alarm_add_outlined),
            onPressed: () => _pickReminder(note),
          ),
          PopupMenuButton<String>(
            onSelected: (action) => _onMenu(action, note),
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'kind',
                child: Text(
                  note.isChecklist ? 'Convert to text note' : 'Convert to checklist',
                ),
              ),
              const PopupMenuItem(value: 'copy', child: Text('Copy as Markdown')),
              const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
              PopupMenuItem(
                value: 'archive',
                child: Text(note.archived ? 'Unarchive' : 'Archive'),
              ),
              const PopupMenuItem(value: 'trash', child: Text('Move to trash')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          TextField(
            controller: _title,
            onChanged: (_) => _save(note),
            maxLines: null,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
            decoration: const InputDecoration(
              hintText: 'Title',
              filled: false,
              border: InputBorder.none,
            ),
          ),
          Text(
            'Edited ${Formatters.relative(note.updatedAt)} · $words words'
            '${words > 0 ? ' · ${TextUtils.readingMinutes(_body.text)} min read' : ''}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (note.hasReminder)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Icon(
                    Icons.alarm,
                    size: 15,
                    color: note.reminderDue
                        ? theme.colorScheme.error
                        : theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Reminder ${Formatters.dateTime(note.reminderAt!)}',
                    style: theme.textTheme.labelMedium,
                  ),
                  TextButton(
                    onPressed: () => provider.updateNote(
                      note.copyWith(clearReminder: true),
                    ),
                    child: const Text('Clear'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          if (note.isChecklist)
            ChecklistEditor(
              items: note.items,
              onChanged: (items) => _save(note, items: items),
            )
          else
            TextField(
              controller: _body,
              onChanged: (_) => _save(note),
              maxLines: null,
              minLines: 10,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
              decoration: const InputDecoration(
                hintText: 'Start writing… use #tags anywhere',
                filled: false,
                border: InputBorder.none,
              ),
            ),
          const Divider(height: 36),
          Text('Colour', style: theme.textTheme.titleSmall),
          const SizedBox(height: 10),
          ColorPickerRow(
            selected: note.colorIndex,
            onChanged: (index) =>
                provider.updateNote(note.copyWith(colorIndex: index)),
          ),
          const SizedBox(height: 22),
          Text('Folder', style: theme.textTheme.titleSmall),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final folder in provider.folders)
                ChoiceChip(
                  label: Text(folder.name),
                  selected: note.folder == folder.name,
                  onSelected: (_) =>
                      provider.updateNote(note.copyWith(folder: folder.name)),
                ),
            ],
          ),
          const SizedBox(height: 22),
          Text('Tags', style: theme.textTheme.titleSmall),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in note.tags)
                TagChip(
                  tag: tag,
                  onDeleted: () => provider.updateNote(
                    note.copyWith(
                      tags: note.tags.where((t) => t != tag).toList(),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _tagInput,
                  decoration: const InputDecoration(
                    hintText: 'Add a tag, e.g. exam',
                    isDense: true,
                  ),
                  onSubmitted: (_) => _addTag(note),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(onPressed: () => _addTag(note), child: const Text('Add')),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final tag in AppConstants.suggestedTags)
                if (!note.tags.contains(tag))
                  ActionChip(
                    label: Text('#$tag'),
                    onPressed: () => provider.updateNote(
                      note.copyWith(tags: [...note.tags, tag]..sort()),
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }

  void _addTag(Note note) {
    final tag = TextUtils.normaliseTag(_tagInput.text);
    if (tag.isEmpty || note.tags.contains(tag)) return;
    context.read<NotesProvider>().updateNote(
          note.copyWith(tags: [...note.tags, tag]..sort()),
        );
    _tagInput.clear();
  }

  Future<void> _pickReminder(Note note) async {
    final provider = context.read<NotesProvider>();
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: note.reminderAt ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        note.reminderAt ?? now.add(const Duration(hours: 1)),
      ),
    );
    if (time == null || !mounted) return;
    provider.updateNote(
      note.copyWith(
        reminderAt: DateTime(date.year, date.month, date.day, time.hour, time.minute),
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reminder saved on this note')),
      );
    }
  }

  void _onMenu(String action, Note note) {
    final provider = context.read<NotesProvider>();
    switch (action) {
      case 'kind':
        if (note.isChecklist) {
          provider.updateNote(
            note.copyWith(
              kind: NoteKind.text,
              body: note.items
                  .map((i) => '${i.done ? '✓' : '○'} ${i.text}')
                  .join('\n'),
            ),
          );
          _body.text = provider.noteById(note.id)?.body ?? '';
        } else {
          final lines = _body.text
              .split('\n')
              .map((l) => l.trim())
              .where((l) => l.isNotEmpty)
              .toList();
          provider.updateNote(
            note.copyWith(
              kind: NoteKind.checklist,
              items: [
                for (var i = 0; i < lines.length; i++)
                  ChecklistItem(id: 'item-${note.id}-$i', text: lines[i]),
                if (lines.isEmpty)
                  ChecklistItem(
                    id: 'item-${DateTime.now().microsecondsSinceEpoch}',
                    text: '',
                  ),
              ],
            ),
          );
        }
      case 'copy':
        Clipboard.setData(
          ClipboardData(text: ExportService.noteToMarkdown(note)),
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Copied as Markdown')),
        );
      case 'duplicate':
        provider.duplicate(note.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Note duplicated')),
        );
      case 'archive':
        if (note.archived) {
          provider.unarchive(note.id);
        } else {
          provider.archive(note.id);
          Navigator.of(context).pop();
        }
      case 'trash':
        provider.moveToTrash(note.id);
        Navigator.of(context).pop();
    }
  }
}
