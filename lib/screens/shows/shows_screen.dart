import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ce_keeps/core/theme/app_theme.dart';
import 'package:ce_keeps/providers/show_provider.dart';
import 'package:ce_keeps/widgets/app_shell.dart';

class ShowsScreen extends ConsumerWidget {
  const ShowsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shows = ref.watch(showProvider);
    final now = DateTime.now();
    final upcoming = shows.where((s) => s.eventDate.isAfter(now)).toList()..sort((a, b) => a.eventDate.compareTo(b.eventDate));
    final past = shows.where((s) => s.eventDate.isBefore(now)).toList()..sort((a, b) => b.eventDate.compareTo(a.eventDate));

    final months = ['JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN', 'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC'];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GlassAppBar(
              title: 'CE Keeps',
              actions: [
                IconButton(
                  icon: const Icon(Icons.add, color: AppTheme.primaryContainer),
                  onPressed: () => Navigator.pushNamed(context, '/shows/add'),
                ),
                IconButton(
                  icon: const Icon(Icons.auto_awesome, color: AppTheme.primaryContainer),
                  onPressed: () => Navigator.pushNamed(context, '/shows/builder'),
                ),
              ],
            ),
            Expanded(
              child: shows.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(color: AppTheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(48)),
                            child: const Icon(Icons.event_busy, size: 40, color: AppTheme.outline),
                          ),
                          const SizedBox(height: 16),
                          const Text('No shows yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
                          const SizedBox(height: 8),
                          const Text('Create a new show with AI assistance', style: TextStyle(color: AppTheme.secondary, fontFamily: 'Inter')),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () => Navigator.pushNamed(context, '/shows/builder'),
                            icon: const Icon(Icons.auto_awesome),
                            label: const Text('Create with AI'),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
                      children: [
                        if (upcoming.isNotEmpty) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('UPCOMING', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: AppTheme.secondaryContainer, borderRadius: BorderRadius.circular(999)),
                                child: Text('${upcoming.length} Shows', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, fontFamily: 'Inter', color: AppTheme.onSecondaryContainer)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ...upcoming.map((s) => Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceContainerLowest,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppTheme.outlineVariant),
                                ),
                                child: Material(
                                  color: Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () => Navigator.pushNamed(context, '/shows/${s.id}'),
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 64,
                                            height: 64,
                                            decoration: BoxDecoration(
                                              color: AppTheme.primaryContainer,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Text(months[s.eventDate.month - 1], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.onPrimary, fontFamily: 'Inter', letterSpacing: 0.5)),
                                                Text('${s.eventDate.day}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.onPrimary, fontFamily: 'Inter')),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(s.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Inter'), maxLines: 1, overflow: TextOverflow.ellipsis),
                                                const SizedBox(height: 4),
                                                Text(s.venue ?? '', style: const TextStyle(fontSize: 12, color: AppTheme.secondary, fontFamily: 'Inter')),
                                                const SizedBox(height: 8),
                                                Row(
                                                  children: [
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: AppTheme.tertiaryContainer.withAlpha(25),
                                                        borderRadius: BorderRadius.circular(4),
                                                        border: Border.all(color: AppTheme.tertiaryContainer.withAlpha(50)),
                                                      ),
                                                      child: Text(s.status.label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Inter', color: AppTheme.tertiaryContainer)),
                                                    ),
                                                    const Spacer(),
                                                    const Icon(Icons.task_alt, size: 14, color: AppTheme.secondary),
                                                    const SizedBox(width: 4),
                                                    Text('${s.checkedItems}/${s.totalItems}', style: const TextStyle(fontSize: 12, color: AppTheme.secondary, fontFamily: 'Inter')),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              )),
                        ],
                        if (past.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          const Text('PAST', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, fontFamily: 'Inter', color: AppTheme.onSurfaceVariant)),
                          const SizedBox(height: 16),
                          ...past.map((s) => Opacity(
                                opacity: 0.7,
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 16),
                                  decoration: BoxDecoration(
                                    color: AppTheme.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppTheme.outlineVariant.withAlpha(80)),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 64,
                                          height: 64,
                                          decoration: BoxDecoration(color: AppTheme.outlineVariant, borderRadius: BorderRadius.circular(8)),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Text(months[s.eventDate.month - 1], style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.onSurfaceVariant, fontFamily: 'Inter')),
                                              Text('${s.eventDate.day}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.onSurfaceVariant, fontFamily: 'Inter')),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(s.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
                                              Text(s.venue ?? '', style: const TextStyle(fontSize: 12, color: AppTheme.secondary, fontFamily: 'Inter')),
                                              const SizedBox(height: 8),
                                              Row(
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                    decoration: BoxDecoration(color: AppTheme.outlineVariant, borderRadius: BorderRadius.circular(4)),
                                                    child: const Text('Completed', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Inter', color: AppTheme.onSurfaceVariant)),
                                                  ),
                                                  const Spacer(),
                                                  const Icon(Icons.task_alt, size: 14, color: AppTheme.secondary),
                                                  const SizedBox(width: 4),
                                                  Text('${s.checkedItems}/${s.totalItems}', style: const TextStyle(fontSize: 12, color: AppTheme.secondary, fontFamily: 'Inter')),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              )),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
