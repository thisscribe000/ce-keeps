import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ce_keeps/core/theme/app_theme.dart';
import 'package:ce_keeps/core/constants/app_constants.dart';
import 'package:ce_keeps/providers/inventory_provider.dart';

class AddItemScreen extends ConsumerStatefulWidget {
  const AddItemScreen({super.key});

  @override
  ConsumerState<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends ConsumerState<AddItemScreen> {
  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _serialCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  ItemCategory _category = ItemCategory.audio;
  String _location = 'Main Storage';
  int _quantity = 1;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _modelCtrl.dispose();
    _serialCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_nameCtrl.text.trim().isEmpty) return;
    ref.read(inventoryProvider.notifier).addItem(
          name: _nameCtrl.text.trim(),
          category: _category,
          brand: _brandCtrl.text.trim().isEmpty ? null : _brandCtrl.text.trim(),
          modelNumber: _modelCtrl.text.trim().isEmpty ? null : _modelCtrl.text.trim(),
          serialNumber: _serialCtrl.text.trim().isEmpty ? null : _serialCtrl.text.trim(),
          location: _location,
          quantity: _quantity,
          notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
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
                      const Text('Add Item', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.primaryContainer, fontFamily: 'Inter')),
                      const Spacer(),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(Icons.person, size: 18, color: AppTheme.secondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text('CATEGORY', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.onSurfaceVariant, fontFamily: 'Inter', letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.2,
                    children: ItemCategory.values.map((cat) {
                      final sel = _category == cat;
                      return GestureDetector(
                        onTap: () => setState(() => _category = cat),
                        child: Container(
                          decoration: BoxDecoration(
                            color: sel ? AppTheme.secondaryContainer : AppTheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: sel ? AppTheme.primaryContainer : AppTheme.outlineVariant),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(_catIcon(cat.label), color: sel ? AppTheme.primaryContainer : AppTheme.secondary, size: 24),
                              const SizedBox(height: 4),
                              Text(cat.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: sel ? AppTheme.primaryContainer : AppTheme.secondary, fontFamily: 'Inter')),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  _InsetGroup(children: [
                    _FormRow(label: 'Equipment Name', child: TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(hintText: 'e.g. ARRI SkyPanel S60-C', border: InputBorder.none, fillColor: Colors.transparent, filled: true),
                    )),
                    _FormRow(label: 'Brand', child: TextField(
                      controller: _brandCtrl,
                      decoration: const InputDecoration(hintText: 'Brand', border: InputBorder.none, fillColor: Colors.transparent, filled: true),
                    )),
                    _FormRow(label: 'Model', child: TextField(
                      controller: _modelCtrl,
                      decoration: const InputDecoration(hintText: 'Model #', border: InputBorder.none, fillColor: Colors.transparent, filled: true),
                    )),
                    _FormRow(label: 'Serial Number', child: TextField(
                      controller: _serialCtrl,
                      decoration: const InputDecoration(hintText: 'Optional', border: InputBorder.none, fillColor: Colors.transparent, filled: true),
                    )),
                    _FormRow(label: 'Location', child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _location,
                        isExpanded: true,
                        items: AppConstants.locations.map((l) => DropdownMenuItem(value: l, child: Text(l, style: const TextStyle(fontSize: 16, fontFamily: 'Inter')))).toList(),
                        onChanged: (v) => setState(() => _location = v!),
                      ),
                    )),
                    _FormRow(label: 'Quantity', child: Row(
                      children: [
                        GestureDetector(onTap: () { if (_quantity > 1) setState(() => _quantity--); }, child: const Icon(Icons.remove, color: AppTheme.secondary)),
                        const SizedBox(width: 16),
                        Text('$_quantity', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
                        const SizedBox(width: 16),
                        GestureDetector(onTap: () => setState(() => _quantity++), child: const Icon(Icons.add, color: AppTheme.primaryContainer)),
                      ],
                    )),
                  ]),
                  const SizedBox(height: 20),
                  const Text('NOTES', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.onSurfaceVariant, fontFamily: 'Inter', letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.outlineVariant),
                    ),
                    child: TextField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Additional details...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _save,
                      child: const Text('Add Item', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
                    ),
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

class _InsetGroup extends StatelessWidget {
  final List<Widget> children;
  const _InsetGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.outlineVariant),
      ),
      child: Column(
        children: children.asMap().entries.map((e) {
          return Column(
            children: [
              if (e.key > 0) const Divider(height: 1, indent: 16),
              e.value,
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _FormRow extends StatelessWidget {
  final String label;
  final Widget child;
  const _FormRow({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.primaryContainer, fontFamily: 'Inter')),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}
