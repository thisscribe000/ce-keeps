import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ce_keeps/core/theme/app_theme.dart';

class BudgetPrepScreen extends ConsumerStatefulWidget {
  const BudgetPrepScreen({super.key});

  @override
  ConsumerState<BudgetPrepScreen> createState() => _BudgetPrepScreenState();
}

class _BudgetPrepScreenState extends ConsumerState<BudgetPrepScreen> {
  final _itemCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  final _priceCtrl = TextEditingController();
  final _orgCtrl = TextEditingController();
  final _purposeCtrl = TextEditingController();
  final List<Map<String, dynamic>> _quoteItems = [];

  void _addItem() {
    if (_itemCtrl.text.trim().isEmpty) return;
    setState(() {
      _quoteItems.add({
        'name': _itemCtrl.text.trim(),
        'qty': int.tryParse(_qtyCtrl.text) ?? 1,
        'price': double.tryParse(_priceCtrl.text) ?? 0,
      });
      _itemCtrl.clear();
      _qtyCtrl.text = '1';
      _priceCtrl.clear();
    });
  }

  void _removeItem(int i) => setState(() => _quoteItems.removeAt(i));

  double get _total => _quoteItems.fold(0.0, (s, i) => s + ((i['qty'] as int) * (i['price'] as double)));

  @override
  void dispose() {
    _itemCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    _orgCtrl.dispose();
    _purposeCtrl.dispose();
    super.dispose();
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
                      IconButton(icon: const Icon(Icons.arrow_back, color: AppTheme.primaryContainer), onPressed: () => Navigator.pop(context)),
                      const Text('Budget / Quote', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.primaryContainer, fontFamily: 'Inter')),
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
                        const Text('New Quote Request', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.onPrimaryContainer, fontFamily: 'Inter')),
                        const SizedBox(height: 12),
                        TextField(controller: _orgCtrl, decoration: const InputDecoration(labelText: 'Organization / Department', hintText: 'e.g. Youth Ministry')),
                        const SizedBox(height: 12),
                        TextField(controller: _purposeCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Purpose', hintText: 'e.g. New sound system for sanctuary')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('ADD ITEMS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.onSurfaceVariant, fontFamily: 'Inter', letterSpacing: 0.5)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        TextField(controller: _itemCtrl, decoration: const InputDecoration(labelText: 'Equipment Name', hintText: 'e.g. Shure SM58')),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: TextField(controller: _qtyCtrl, decoration: const InputDecoration(labelText: 'Qty'), keyboardType: TextInputType.number)),
                            const SizedBox(width: 12),
                            Expanded(child: TextField(controller: _priceCtrl, decoration: const InputDecoration(labelText: 'Unit Price (\$)'), keyboardType: TextInputType.number)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(onPressed: _addItem, icon: const Icon(Icons.add, size: 18), label: const Text('Add to Quote')),
                        ),
                      ],
                    ),
                  ),
                  if (_quoteItems.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    const Text('QUOTE ITEMS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.onSurfaceVariant, fontFamily: 'Inter', letterSpacing: 0.5)),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.outlineVariant),
                      ),
                      child: Column(
                        children: _quoteItems.asMap().entries.map((e) {
                          final i = e.value;
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.outlineVariant, width: 0.5))),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(i['name'] as String, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
                                      Text('${i['qty']} x \$${(i['price'] as double).toStringAsFixed(2)}', style: const TextStyle(fontSize: 13, color: AppTheme.secondary, fontFamily: 'Inter')),
                                    ],
                                  ),
                                ),
                                Text('\$${((i['qty'] as int) * (i['price'] as double)).toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
                                IconButton(icon: const Icon(Icons.remove_circle_outline, color: AppTheme.error, size: 20), onPressed: () => _removeItem(e.key)),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryContainer.withAlpha(20),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.primaryContainer.withAlpha(50)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Estimate', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, fontFamily: 'Inter')),
                          Text('\$${_total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppTheme.primaryContainer, fontFamily: 'Inter')),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _quoteItems.isEmpty ? null : () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Quote generated for ${_orgCtrl.text.isNotEmpty ? _orgCtrl.text : "organization"} - Total: \$${_total.toStringAsFixed(2)}')),
                        );
                      },
                      icon: const Icon(Icons.description),
                      label: const Text('Generate Quote Document'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: AppTheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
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
}
