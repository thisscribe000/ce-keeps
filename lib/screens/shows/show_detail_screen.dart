import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ce_keeps/core/theme/app_theme.dart';
import 'package:ce_keeps/core/constants/app_constants.dart';
import 'package:ce_keeps/models/show_item.dart';
import 'package:ce_keeps/providers/show_provider.dart';

class ShowDetailScreen extends ConsumerWidget {
  final String showId;
  const ShowDetailScreen({super.key, required this.showId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shows = ref.watch(showProvider);
    final show = shows.where((s) => s.id == showId).firstOrNull;
    if (show == null) return const Scaffold(body: Center(child: Text('Not found')));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              decoration: const BoxDecoration(
                color: AppTheme.surface,
                border: Border(bottom: BorderSide(color: AppTheme.outlineVariant, width: 0.5)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  height: 64,
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: AppTheme.primaryContainer),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 4),
                      Expanded(child: Text(show.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.onSurface, fontFamily: 'Inter'), overflow: TextOverflow.ellipsis)),
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, color: AppTheme.onSurface),
                        onSelected: (v) {
                          if (v == 'delete') _delete(context, ref, show.id);
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, color: AppTheme.error, size: 18), SizedBox(width: 8), Text('Delete', style: TextStyle(color: AppTheme.error))])),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 120),
                children: [
                  Row(
                    children: [
                      _InfoTile(label: 'DATE', value: DateFormat.yMMMd().format(show.eventDate)),
                      const SizedBox(width: 8),
                      _InfoTile(label: 'VENUE', value: show.venue ?? 'TBD'),
                      const SizedBox(width: 8),
                      _InfoTile(label: 'ITEMS', value: '${show.totalItems} Total'),
                    ],
                  ),
                  if (show.notes != null && show.notes!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('INTERNAL NOTES', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.secondary, fontFamily: 'Inter', letterSpacing: 0.5)),
                          const SizedBox(height: 8),
                          Text(show.notes!, style: const TextStyle(fontSize: 14, color: AppTheme.onSurfaceVariant, fontFamily: 'Inter', height: 1.4)),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Equipment List', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
                      Text('${show.completionPercentage.round()}% Ready', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.primaryContainer, fontFamily: 'Inter')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: show.totalItems > 0 ? show.checkedItems / show.totalItems : 0,
                      backgroundColor: AppTheme.surfaceContainerHighest,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryContainer),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (show.items.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.outlineVariant),
                      ),
                      child: const Center(child: Text('No items added yet', style: TextStyle(color: AppTheme.secondary, fontFamily: 'Inter'))),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.outlineVariant),
                      ),
                      child: Column(
                        children: show.items.map((item) => _ChecklistItem(
                              item: item,
                              onToggle: () => ref.read(showProvider.notifier).toggleItemCheck(show.id, item.itemId),
                            )).toList(),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                color: AppTheme.surface,
                border: Border(top: BorderSide(color: AppTheme.outlineVariant, width: 0.5)),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _addItem(context, ref, show.id),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add Item'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final ns = show.status == ShowStatus.planned ? ShowStatus.inProgress : show.status == ShowStatus.inProgress ? ShowStatus.completed : ShowStatus.planned;
                            ref.read(showProvider.notifier).updateShow(show.copyWith(status: ns));
                          },
                          icon: Icon(show.status == ShowStatus.completed ? Icons.replay : Icons.play_arrow, size: 18),
                          label: Text(show.status == ShowStatus.planned ? 'Start Show' : show.status == ShowStatus.inProgress ? 'Complete' : 'Reopen'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _delete(BuildContext context, WidgetRef ref, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Show'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () { ref.read(showProvider.notifier).deleteShow(id); Navigator.pop(ctx); Navigator.pop(context); }, child: const Text('Delete', style: TextStyle(color: AppTheme.error))),
        ],
      ),
    );
  }

  void _addItem(BuildContext context, WidgetRef ref, String showId) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Item'),
        content: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'Item name'), autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () {
            if (ctrl.text.trim().isNotEmpty) {
              ref.read(showProvider.notifier).addItemToShow(showId, ShowItem(itemId: ctrl.text.trim().toLowerCase().replaceAll(' ', '-'), itemName: ctrl.text.trim()));
              Navigator.pop(ctx);
            }
          }, child: const Text('Add')),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label, value;
  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.secondary, fontFamily: 'Inter', letterSpacing: 0.5)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.onSurfaceVariant, fontFamily: 'Inter')),
          ],
        ),
      ),
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  final dynamic item;
  final VoidCallback onToggle;
  const _ChecklistItem({required this.item, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final checked = item.isChecked as bool;
    return InkWell(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppTheme.outlineVariant, width: 0.5)),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: checked ? AppTheme.success : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: checked ? AppTheme.success : AppTheme.outlineVariant, width: 2),
              ),
              child: checked ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(item.itemName as String, style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: checked ? AppTheme.secondary : AppTheme.onSurface,
                decoration: checked ? TextDecoration.lineThrough : null,
                fontFamily: 'Inter',
              )),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: AppTheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(6)),
              child: Text('x${item.quantity}', style: const TextStyle(fontSize: 12, color: AppTheme.secondary, fontFamily: 'Inter')),
            ),
          ],
        ),
      ),
    );
  }
}
