enum NoteSort { updatedDesc, createdDesc, titleAsc, pinnedFirst }

enum NoteLayout { grid, list }

/// Persisted user preferences.
class AppSettings {
  const AppSettings({
    this.themeModeIndex = 0, // 0 system, 1 light, 2 dark
    this.layout = NoteLayout.grid,
    this.sort = NoteSort.pinnedFirst,
    this.showPreview = true,
  });

  final int themeModeIndex;
  final NoteLayout layout;
  final NoteSort sort;
  final bool showPreview;

  AppSettings copyWith({
    int? themeModeIndex,
    NoteLayout? layout,
    NoteSort? sort,
    bool? showPreview,
  }) {
    return AppSettings(
      themeModeIndex: themeModeIndex ?? this.themeModeIndex,
      layout: layout ?? this.layout,
      sort: sort ?? this.sort,
      showPreview: showPreview ?? this.showPreview,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeModeIndex': themeModeIndex,
        'layout': layout.name,
        'sort': sort.name,
        'showPreview': showPreview,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        themeModeIndex: json['themeModeIndex'] as int? ?? 0,
        layout:
            json['layout'] == 'list' ? NoteLayout.list : NoteLayout.grid,
        sort: NoteSort.values.firstWhere(
          (s) => s.name == json['sort'],
          orElse: () => NoteSort.pinnedFirst,
        ),
        showPreview: json['showPreview'] as bool? ?? true,
      );
}
