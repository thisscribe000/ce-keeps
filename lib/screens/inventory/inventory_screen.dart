import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ce_keeps/core/theme/app_theme.dart';
import 'package:ce_keeps/providers/inventory_provider.dart';
import 'package:ce_keeps/widgets/app_shell.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  final _searchCtrl = TextEditingController();
  String _category = 'All';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(inventoryProvider);
    final q = _searchCtrl.text.toLowerCase();
    final filtered = items.where((i) {
      if (q.isNotEmpty && !i.name.toLowerCase().contains(q) && !(i.brand?.toLowerCase().contains(q) ?? false)) return false;
      if (_category != 'All' && i.category.label != _category) return false;
      return true;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            GlassAppBar(
              title: 'CE Keeps',
              actions: [
                IconButton(
                  icon: const Icon(Icons.add, color: AppTheme.primaryContainer),
                  onPressed: () => Navigator.pushNamed(context, '/inventory/add'),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search equipment...',
                  prefixIcon: const Icon(Icons.search, color: AppTheme.outline, size: 24),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _CategoryChip(label: 'All', selected: _category == 'All', onTap: () => setState(() => _category = 'All')),
                  ...['Audio', 'Lighting', 'Video', 'Staging', 'Cabling'].map((c) => _CategoryChip(
                        label: c,
                        selected: _category == c,
                        onTap: () => setState(() => _category = c),
                      )),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('No items found', style: TextStyle(color: AppTheme.secondary, fontFamily: 'Inter')),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: () => Navigator.pushNamed(context, '/inventory/add'),
                            icon: const Icon(Icons.add),
                            label: const Text('Add Item'),
                          ),
                        ],
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 1,
                        childAspectRatio: 5.5,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, i) {
                        final item = filtered[i];
                        final low = item.isLowStock;
                        return Container(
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
                              onTap: () => Navigator.pushNamed(context, '/inventory/${item.id}'),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: AppTheme.primaryContainer.withAlpha(25),
                                        borderRadius: BorderRadius.circular(22),
                                      ),
                                      child: Icon(_catIcon(item.category.label), color: AppTheme.primaryContainer, size: 22),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(item.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.onSurface, fontFamily: 'Inter'), maxLines: 1, overflow: TextOverflow.ellipsis),
                                          Text('${item.category.label}  •  ${item.location}', style: const TextStyle(fontSize: 12, color: AppTheme.secondary, fontFamily: 'Inter', letterSpacing: 0.5)),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text('${item.availableQuantity}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: low ? AppTheme.error : AppTheme.success, fontFamily: 'Inter')),
                                        const Text('Units', style: TextStyle(fontSize: 12, color: AppTheme.secondary, fontFamily: 'Inter')),
                                      ],
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.more_vert, color: AppTheme.outline, size: 20),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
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

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CategoryChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : AppTheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(label, style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: selected ? AppTheme.onPrimary : AppTheme.secondary,
          fontFamily: 'Inter',
        )),
      ),
    );
  }
}
