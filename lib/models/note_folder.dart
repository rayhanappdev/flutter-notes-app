/// A user folder that groups notes.
class NoteFolder {
  const NoteFolder({required this.name, this.iconIndex = 0});

  final String name;
  final int iconIndex;

  Map<String, dynamic> toJson() => {'name': name, 'iconIndex': iconIndex};

  factory NoteFolder.fromJson(Map<String, dynamic> json) => NoteFolder(
        name: json['name'] as String? ?? 'Personal',
        iconIndex: json['iconIndex'] as int? ?? 0,
      );

  @override
  bool operator ==(Object other) =>
      other is NoteFolder && other.name == name && other.iconIndex == iconIndex;

  @override
  int get hashCode => Object.hash(name, iconIndex);
}
