import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ce_keeps/core/theme/app_theme.dart';
import 'package:ce_keeps/core/constants/app_constants.dart';
import 'package:ce_keeps/providers/inventory_provider.dart';


class UploadInventoryScreen extends ConsumerStatefulWidget {
  const UploadInventoryScreen({super.key});

  @override
  ConsumerState<UploadInventoryScreen> createState() => _UploadInventoryScreenState();
}

class _UploadInventoryScreenState extends ConsumerState<UploadInventoryScreen> {
  final _bulkCtrl = TextEditingController();
  String _sortMethod = 'category';
  List<Map<String, String>> _parsedItems = [];


  static const _csvTemplate = 'name,category,brand,location,quantity\nShure SM58,Audio,Shure,Main Storage,4\nLED Par 64,Lighting,Chauvet,Main Storage,8';

  void _parseCSV(String text) {
    final lines = text.trim().split('\n');
    if (lines.length < 2) return;
    final headers = lines[0].split(',').map((h) => h.trim().toLowerCase()).toList();
    final items = <Map<String, String>>[];
    for (int i = 1; i < lines.length; i++) {
      final vals = lines[i].split(',').map((v) => v.trim()).toList();
      if (vals.length >= headers.length) {
        final map = <String, String>{};
        for (int j = 0; j < headers.length; j++) {
          map[headers[j]] = vals[j];
        }
        items.add(map);
      }
    }
    setState(() => _parsedItems = items);
  }

  void _importAll() {
    for (final p in _parsedItems) {
      final cat = ItemCategory.values.firstWhere(
        (c) => c.label.toLowerCase() == (p['category']?.toLowerCase() ?? ''),
        orElse: () => ItemCategory.other,
      );
      ref.read(inventoryProvider.notifier).addItem(
            name: p['name'] ?? 'Unknown',
            category: cat,
            brand: p['brand'],
            location: p['location'] ?? 'Main Storage',
            quantity: int.tryParse(p['quantity'] ?? '1') ?? 1,
          );
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Imported ${_parsedItems.length} items')),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _bulkCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(inventoryProvider);
    List<dynamic> sorted = [...items];
    if (_sortMethod == 'category') {
      sorted.sort((a, b) => a.category.label.compareTo(b.category.label));
    } else if (_sortMethod == 'location') {
      sorted.sort((a, b) => a.location.compareTo(b.location));
    } else if (_sortMethod == 'quantity') {
      sorted.sort((a, b) => b.quantity.compareTo(a.quantity));
    } else if (_sortMethod == 'name') {
      sorted.sort((a, b) => a.name.compareTo(b.name));
    }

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
                      IconButton(icon: const Icon(Icons.arrow_back, color: AppTheme.primaryContainer), onPressed: () => Navigator.pop(context)),
                      const Text('Upload Inventory', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.primaryContainer, fontFamily: 'Inter')),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppTheme.tertiaryContainer, borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Bulk Import via CSV', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.onPrimaryContainer, fontFamily: 'Inter')),
                        const SizedBox(height: 8),
                        const Text('Paste comma-separated values. First row must be headers.', style: TextStyle(fontSize: 13, color: AppTheme.onPrimaryContainer, fontFamily: 'Inter')),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _bulkCtrl,
                          maxLines: 6,
                          decoration: InputDecoration(
                            hintText: _csvTemplate,
                            hintStyle: const TextStyle(fontSize: 12, fontFamily: 'monospace', color: AppTheme.outline),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _parseCSV(_bulkCtrl.text),
                                icon: const Icon(Icons.upload_file, size: 18),
                                label: const Text('Parse & Preview'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _parsedItems.isEmpty ? null : _importAll,
                                icon: const Icon(Icons.save_alt, size: 18),
                                label: Text('Import ${_parsedItems.length} items'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (_parsedItems.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text('PREVIEW', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.onSurfaceVariant, fontFamily: 'Inter', letterSpacing: 0.5)),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.outlineVariant),
                      ),
                      child: Column(
                        children: _parsedItems.take(10).map((p) => ListTile(
                          dense: true,
                          title: Text(p['name'] ?? '', style: const TextStyle(fontSize: 14, fontFamily: 'Inter')),
                          subtitle: Text('${p['category'] ?? ''}  •  ${p['location'] ?? ''}', style: const TextStyle(fontSize: 12, fontFamily: 'Inter')),
                          trailing: Text('x${p['quantity'] ?? '1'}', style: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Inter')),
                        )).toList(),
                      ),
                    ),
                    if (_parsedItems.length > 10)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('+${_parsedItems.length - 10} more items', style: const TextStyle(fontSize: 12, color: AppTheme.secondary, fontFamily: 'Inter')),
                      ),
                  ],
                  const SizedBox(height: 24),
                  const Text('SORT INVENTORY', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.onSurfaceVariant, fontFamily: 'Inter', letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _SortChip(label: 'By Category', selected: _sortMethod == 'category', onTap: () => setState(() => _sortMethod = 'category')),
                        const SizedBox(width: 8),
                        _SortChip(label: 'By Name', selected: _sortMethod == 'name', onTap: () => setState(() => _sortMethod = 'name')),
                        const SizedBox(width: 8),
                        _SortChip(label: 'By Location', selected: _sortMethod == 'location', onTap: () => setState(() => _sortMethod = 'location')),
                        const SizedBox(width: 8),
                        _SortChip(label: 'By Quantity', selected: _sortMethod == 'quantity', onTap: () => setState(() => _sortMethod = 'quantity')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.outlineVariant),
                    ),
                    child: Column(
                      children: (sorted.take(20) as List).map((item) => ListTile(
                        dense: true,
                        leading: Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(color: AppTheme.secondaryContainer.withAlpha(80), borderRadius: BorderRadius.circular(10)),
                          child: Icon(_catIcon(item.category.label), size: 18, color: AppTheme.primaryContainer),
                        ),
                        title: Text(item.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, fontFamily: 'Inter')),
                        subtitle: Text('${item.category.label}  •  ${item.location}', style: const TextStyle(fontSize: 11, fontFamily: 'Inter')),
                        trailing: Text('x${item.quantity}', style: const TextStyle(fontWeight: FontWeight.w700, fontFamily: 'Inter')),
                      )).toList(),
                    ),
                  ),
                  if (sorted.length > 20)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('Showing 20 of ${sorted.length} items', style: const TextStyle(fontSize: 12, color: AppTheme.secondary, fontFamily: 'Inter')),
                    ),
                  const SizedBox(height: 32),
                ],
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
}

class _SortChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SortChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryContainer : AppTheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(label, style: TextStyle(
          fontSize: 12, fontWeight: FontWeight.w500,
          color: selected ? AppTheme.onPrimary : AppTheme.secondary,
          fontFamily: 'Inter',
        )),
      ),
    );
  }
}
