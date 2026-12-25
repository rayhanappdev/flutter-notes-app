import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/notes_provider.dart';
import '../utils/formatters.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_card.dart';

/// Writing insights: totals, checklist progress, folder/tag breakdown.
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<NotesProvider>().stats;
    final theme = Theme.of(context);
    final folderEntries = stats.folderCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final tagEntries = stats.tagCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final maxFolder =
        folderEntries.isEmpty ? 1 : folderEntries.first.value;

    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.25,
            children: [
              StatCard(
                icon: Icons.note_alt_outlined,
                value: '${stats.total}',
                label: 'Total notes',
              ),
              StatCard(
                icon: Icons.push_pin_outlined,
                value: '${stats.pinned}',
                label: 'Pinned',
              ),
              StatCard(
                icon: Icons.checklist,
                value: '${stats.checklists}',
                label: 'Checklists',
              ),
              StatCard(
                icon: Icons.text_fields,
                value: Formatters.compactNumber(stats.totalWords),
                label: 'Words written',
              ),
              StatCard(
                icon: Icons.calendar_view_week_outlined,
                value: '${stats.createdThisWeek}',
                label: 'New this week',
              ),
              StatCard(
                icon: Icons.archive_outlined,
                value: '${stats.archived}',
                label: 'Archived',
              ),
            ],
          ),
          const SectionHeader(title: 'Checklist progress'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          stats.totalItems == 0
                              ? 'No checklist items yet'
                              : '${stats.completedItems} of ${stats.totalItems} items done',
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        '${(stats.checklistCompletion * 100).round()}%',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: stats.checklistCompletion,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ],
              ),
            ),
          ),
          const SectionHeader(title: 'Notes by folder'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: folderEntries.isEmpty
                  ? const Text('No notes yet.')
                  : Column(
                      children: [
                        for (final entry in folderEntries)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 96,
                                  child: Text(
                                    entry.key,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Expanded(
                                  child: LinearProgressIndicator(
                                    value: entry.value / maxFolder,
                                    minHeight: 10,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text('${entry.value}'),
                              ],
                            ),
                          ),
                      ],
                    ),
            ),
          ),
          if (tagEntries.isNotEmpty) ...[
            const SectionHeader(title: 'Top tags'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in tagEntries.take(12))
                  Chip(label: Text('#${entry.key} · ${entry.value}')),
              ],
            ),
          ],
          if (stats.topFolder != null || stats.topTag != null) ...[
            const SizedBox(height: 20),
            Card(
              color: theme.colorScheme.primaryContainer,
              child: ListTile(
                leading: const Icon(Icons.emoji_events_outlined),
                title: Text(
                  'Your busiest folder is ${stats.topFolder ?? '—'}'
                  '${stats.topTag != null ? ' and your top tag is #${stats.topTag}' : ''}.',
                ),
                subtitle: const Text('Keep writing — small notes add up.'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
