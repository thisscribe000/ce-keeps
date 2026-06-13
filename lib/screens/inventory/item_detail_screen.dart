import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ce_keeps/core/theme/app_theme.dart';
import 'package:ce_keeps/models/inventory_item.dart';
import 'package:ce_keeps/providers/inventory_provider.dart';

class ItemDetailScreen extends ConsumerWidget {
  final String itemId;
  const ItemDetailScreen({super.key, required this.itemId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(inventoryProvider);
    final item = items.where((i) => i.id == itemId).firstOrNull;
    if (item == null) return const Scaffold(body: Center(child: Text('Not found')));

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
                        icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.primaryContainer),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 4),
                      Expanded(child: Text(item.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.primaryContainer, fontFamily: 'Inter'), overflow: TextOverflow.ellipsis)),
                      IconButton(
                        icon: const Icon(Icons.delete, color: AppTheme.error),
                        onPressed: () => _delete(context, ref, item),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
                children: [
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 128,
                          height: 128,
                          decoration: BoxDecoration(
                            color: AppTheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: AppTheme.outlineVariant),
                          ),
                          child: Icon(_catIcon(item.category.label), size: 64, color: AppTheme.onSecondaryContainer),
                        ),
                        const SizedBox(height: 16),
                        Text(item.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppTheme.onSurface, fontFamily: 'Inter', letterSpacing: -0.01)),
                        if (item.brand != null || item.modelNumber != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${item.brand ?? ''}  •  ${item.modelNumber ?? ''}',
                              style: const TextStyle(fontSize: 16, color: AppTheme.secondary, fontFamily: 'Inter'),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _InsetInfo(children: [
                    _InfoRow(label: 'Category', value: item.category.label),
                    if (item.serialNumber != null) _InfoRow(label: 'Serial Number', value: item.serialNumber!),
                    _InfoRow(label: 'Location', value: item.location),
                    _InfoRow(label: 'Status', value: item.isLowStock ? 'Low Stock' : item.inUse > 0 ? '${item.inUse} in use' : 'Available',
                        valueColor: item.isLowStock ? AppTheme.error : item.inUse > 0 ? AppTheme.warning : AppTheme.success,
                        dot: true),
                  ]),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      _QtyBox(label: 'TOTAL', value: '${item.quantity}', color: AppTheme.onSurface),
                      const SizedBox(width: 8),
                      _QtyBox(label: 'AVAILABLE', value: '${item.availableQuantity}', color: AppTheme.success),
                      const SizedBox(width: 8),
                      _QtyBox(label: 'IN USE', value: '${item.inUse}', color: AppTheme.warning),
                    ],
                  ),
                  if (item.notes != null && item.notes!.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text('NOTES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.onSurfaceVariant, fontFamily: 'Inter', letterSpacing: 0.5)),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.outlineVariant),
                      ),
                      child: Text(item.notes!, style: const TextStyle(fontSize: 14, color: AppTheme.onSurfaceVariant, fontFamily: 'Inter', height: 1.4)),
                    ),
                  ],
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
                          onPressed: null,
                          icon: const Icon(Icons.build, size: 18),
                          label: const Text('Mark Maintenance'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: item.availableQuantity > 0
                              ? () {
                                  ref.read(inventoryProvider.notifier).checkOutItem(item.id);
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Checked out')));
                                }
                              : null,
                          icon: const Icon(Icons.logout, size: 18),
                          label: const Text('Check Out'),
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

  IconData _catIcon(String label) => switch (label) {
    'Audio' => Icons.volume_up,
    'Lighting' => Icons.lightbulb,
    'Video' => Icons.videocam,
    'Staging' => Icons.layers,
    'Cabling' => Icons.settings_input_component,
    _ => Icons.more_horiz,
  };

  void _delete(BuildContext context, WidgetRef ref, InventoryItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Remove "${item.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () {
            ref.read(inventoryProvider.notifier).deleteItem(item.id);
            Navigator.pop(ctx);
            Navigator.pop(context);
          }, child: const Text('Delete', style: TextStyle(color: AppTheme.error))),
        ],
      ),
    );
  }
}

class _InsetInfo extends StatelessWidget {
  final List<Widget> children;
  const _InsetInfo({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.outlineVariant),
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label, value;
  final Color? valueColor;
  final bool dot;
  const _InfoRow({required this.label, required this.value, this.valueColor, this.dot = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.outlineVariant, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.secondary, fontFamily: 'Inter', letterSpacing: 0.5)),
          Row(
            children: [
              if (dot) Container(width: 8, height: 8, decoration: BoxDecoration(color: valueColor ?? AppTheme.success, shape: BoxShape.circle)),
              if (dot) const SizedBox(width: 6),
              Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: valueColor ?? AppTheme.onSurface, fontFamily: 'Inter')),
            ],
          ),
        ],
      ),
    );
  }
}

class _QtyBox extends StatelessWidget {
  final String label, value;
  final Color color;
  const _QtyBox({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(60)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: color, fontFamily: 'Inter')),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color.withAlpha(180), fontFamily: 'Inter', letterSpacing: 0.5)),
          ],
        ),
      ),
    );
  }
}
