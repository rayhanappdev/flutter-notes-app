# Khata BD 📒 — Flutter Notes App

A beautiful, full-quality Flutter notes app for Bangladesh: text notes and
checklists, folders, `#tags`, pin/archive/trash, reminders, search, writing
insights and Markdown export — all stored safely on-device.

Built by **Md Rabbi Rayhan** as part of a daily open-source project series.

## ✨ Features

- **Notes wall** — staggered two-column grid or list, pinned section,
  greeting header, live search across title/body/folder/tags/checklist items
- **Rich editor** — autosave on every keystroke, word count + reading time,
  8 note colours, folder picker, tag chips with suggestions
- **Checklists** — tickable items with progress bar, convert text ⇄ checklist
  in one tap
- **Organisation** — folders (Personal, Study, Work, Ideas, Shopping + your
  own), `#hashtags` auto-extracted from note text, folder/tag filter chips
- **Pin, archive, trash** — long-press quick actions, restore, empty trash,
  duplicate notes
- **Reminders** — date + time reminder stored on the note, overdue shown in red
- **Insights tab** — total notes, words written, checklist completion,
  notes-by-folder bars, top tags, new-this-week
- **Settings** — system/light/dark theme, grid/list layout, 4 sort orders,
  preview toggle, export all notes as Markdown to the clipboard
- **On-device storage** — atomic JSON writes (temp file + rename) in the app
  documents directory; no account, no server, works fully offline
- **Material 3 UI** — teal/amber palette, dark & light themes, empty/loading
  states, bottom navigation

## 📸 Screenshots

| Notes wall | Editor | Insights |
| --- | --- | --- |
| _Add screenshot_ | _Add screenshot_ | _Add screenshot_ |

## 🛠 Tech stack

- Flutter (Material 3) + Dart
- `provider` for state management
- `path_provider` for on-device JSON persistence
- `intl` for date formatting

## 📁 Folder structure

```text
lib/
├── main.dart                  # entry point, provider wiring
├── app.dart                   # MaterialApp + theme mode
├── theme/
│   ├── app_colors.dart        # brand + note card palettes
│   └── app_theme.dart         # Material 3 light/dark themes
├── models/
│   ├── note.dart              # Note + NoteKind
│   ├── checklist_item.dart
│   ├── note_folder.dart
│   ├── app_settings.dart      # theme/layout/sort preferences
│   └── note_stats.dart        # insights aggregates
├── services/
│   ├── storage_service.dart   # atomic JSON persistence
│   ├── seed_data.dart         # first-launch sample notes/folders
│   └── export_service.dart    # Markdown export
├── providers/
│   ├── notes_provider.dart    # CRUD, filters, folders, stats
│   └── settings_provider.dart
├── screens/
│   ├── home_shell.dart        # bottom navigation
│   ├── notes_screen.dart      # search + note wall
│   ├── editor_screen.dart     # autosaving editor
│   ├── folders_screen.dart
│   ├── archive_trash_screen.dart
│   ├── insights_screen.dart
│   └── settings_screen.dart
├── widgets/
│   ├── note_card.dart
│   ├── checklist_editor.dart
│   ├── color_picker_row.dart
│   ├── search_field.dart
│   ├── empty_state.dart
│   ├── section_header.dart
│   ├── stat_card.dart
│   └── tag_chip.dart
└── utils/
    ├── constants.dart
    ├── formatters.dart
    └── text_utils.dart        # word count, hashtags, preview
test/                          # model, utils, storage, provider, widget tests
```

## ▶️ How to run

```bash
flutter pub get
flutter run
```

Run the test suite:

```bash
flutter analyze
flutter test
```

## 📄 License

MIT — see [LICENSE](LICENSE). © Md Rabbi Rayhan
