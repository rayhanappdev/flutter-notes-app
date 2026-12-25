import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Row of note colour swatches.
class ColorPickerRow extends StatelessWidget {
  const ColorPickerRow({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < AppColors.noteLight.length; i++)
          Tooltip(
            message: AppColors.noteColorNames[i],
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => onChanged(i),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.noteColor(i, brightness),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected == i
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outlineVariant,
                    width: selected == i ? 3 : 1,
                  ),
                ),
                child: selected == i
                    ? Icon(
                        Icons.check,
                        size: 18,
                        color: Theme.of(context).colorScheme.primary,
                      )
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}
