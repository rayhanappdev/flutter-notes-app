import 'package:material_ui/material_ui.dart';

/// Brand and note-card colours for Khata BD.
class AppColors {
  AppColors._();

  static const Color seed = Color(0xFF0F766E); // deep teal
  static const Color accent = Color(0xFFF59E0B); // warm amber

  /// Pastel card backgrounds a note can wear, light theme first.
  static const List<Color> noteLight = [
    Color(0xFFFFFFFF),
    Color(0xFFFEF3C7),
    Color(0xFFD1FAE5),
    Color(0xFFDBEAFE),
    Color(0xFFFCE7F3),
    Color(0xFFEDE9FE),
    Color(0xFFFFEDD5),
    Color(0xFFE0F2FE),
  ];

  /// Matching card backgrounds for the dark theme.
  static const List<Color> noteDark = [
    Color(0xFF1F2937),
    Color(0xFF453A12),
    Color(0xFF123B2A),
    Color(0xFF172E4D),
    Color(0xFF451A33),
    Color(0xFF2E2152),
    Color(0xFF452A12),
    Color(0xFF12303F),
  ];

  static const List<String> noteColorNames = [
    'Default',
    'Sand',
    'Mint',
    'Sky',
    'Rose',
    'Lavender',
    'Peach',
    'Ice',
  ];

  static Color noteColor(int index, Brightness brightness) {
    final palette = brightness == Brightness.dark ? noteDark : noteLight;
    return palette[index.clamp(0, palette.length - 1)];
  }
}
