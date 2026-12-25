import 'package:material_ui/material_ui.dart';

import '../models/checklist_item.dart';

/// Editable checklist rows inside the note editor.
class ChecklistEditor extends StatelessWidget {
  const ChecklistEditor({
    super.key,
    required this.items,
    required this.onChanged,
  });

  final List<ChecklistItem> items;
  final ValueChanged<List<ChecklistItem>> onChanged;

  void _update(int index, ChecklistItem item) {
    final next = [...items];
    next[index] = item;
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Checkbox(
                  value: items[i].done,
                  onChanged: (value) =>
                      _update(i, items[i].copyWith(done: value ?? false)),
                ),
                Expanded(
                  child: TextFormField(
                    key: ValueKey(items[i].id),
                    initialValue: items[i].text,
                    decoration: const InputDecoration(
                      hintText: 'List item…',
                      isDense: true,
                    ),
                    style: TextStyle(
                      decoration: items[i].done
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                    onChanged: (value) =>
                        _update(i, items[i].copyWith(text: value)),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: 'Remove item',
                  onPressed: () =>
                      onChanged([...items]..removeAt(i)),
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => onChanged([
              ...items,
              ChecklistItem(
                id: 'item-${DateTime.now().microsecondsSinceEpoch}',
                text: '',
              ),
            ]),
            icon: const Icon(Icons.add),
            label: const Text('Add item'),
          ),
        ),
      ],
    );
  }
}
