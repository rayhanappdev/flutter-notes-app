import 'package:material_ui/material_ui.dart';

/// A `#tag` pill used on cards and in the editor.
class TagChip extends StatelessWidget {
  const TagChip({super.key, required this.tag, this.onDeleted, this.onTap});

  final String tag;
  final VoidCallback? onDeleted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InputChip(
      label: Text('#$tag'),
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
      onDeleted: onDeleted,
    );
  }
}
