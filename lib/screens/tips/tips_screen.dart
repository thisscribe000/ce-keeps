import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:ce_keeps/core/theme/app_theme.dart';
import 'package:ce_keeps/providers/tips_provider.dart';
import 'package:ce_keeps/widgets/app_shell.dart';

class TipsScreen extends ConsumerStatefulWidget {
  const TipsScreen({super.key});

  @override
  ConsumerState<TipsScreen> createState() => _TipsScreenState();
}

class _TipsScreenState extends ConsumerState<TipsScreen> {
  final _searchCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  String _newCategory = 'General';
  bool _showSheet = false;

  final _cats = ['General', 'Audio', 'Lighting', 'Video', 'Safety'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  void _saveTip() {
    if (_titleCtrl.text.trim().isEmpty || _contentCtrl.text.trim().isEmpty) return;
    ref.read(tipsProvider.notifier).addTip(title: _titleCtrl.text.trim(), content: _contentCtrl.text.trim(), category: _newCategory);
    _titleCtrl.clear();
    _contentCtrl.clear();
    setState(() => _showSheet = false);
  }

  @override
  Widget build(BuildContext context) {
    final tips = ref.watch(tipsProvider);
    final q = _searchCtrl.text.toLowerCase();
    final filtered = tips.where((t) => q.isEmpty || t.title.toLowerCase().contains(q) || t.content.toLowerCase().contains(q) || t.category.toLowerCase().contains(q)).toList();

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                GlassAppBar(
                  title: 'CE Keeps',
                  actions: [
                    GestureDetector(
                      onTap: () => setState(() => _showSheet = true),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: AppTheme.primaryContainer, borderRadius: BorderRadius.circular(20)),
                        child: const Icon(Icons.add, color: AppTheme.onPrimary, size: 20),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Search tips and notes...',
                      prefixIcon: Icon(Icons.search, color: AppTheme.outline, size: 24),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 96,
                                height: 96,
                                decoration: BoxDecoration(color: AppTheme.surfaceContainer, borderRadius: BorderRadius.circular(48)),
                                child: const Icon(Icons.lightbulb_outline, size: 40, color: AppTheme.outline),
                              ),
                              const SizedBox(height: 16),
                              const Text('No tips yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
                              const SizedBox(height: 8),
                              const Text('Build your knowledge base', style: TextStyle(color: AppTheme.secondary, fontFamily: 'Inter')),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: () => setState(() => _showSheet = true),
                                icon: const Icon(Icons.add),
                                label: const Text('Add a tip'),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 1,
                            childAspectRatio: 2.8,
                            mainAxisSpacing: 12,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (context, i) {
                            final tip = filtered[i];
                            return GestureDetector(
                              onLongPress: () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Delete Tip'),
                                    content: Text('Remove "${tip.title}"?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                                      TextButton(onPressed: () { ref.read(tipsProvider.notifier).deleteTip(tip.id); Navigator.pop(ctx); }, child: const Text('Delete', style: TextStyle(color: AppTheme.error))),
                                    ],
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceContainerLowest,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppTheme.outlineVariant),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(color: AppTheme.secondaryContainer, borderRadius: BorderRadius.circular(6)),
                                          child: Text(tip.category, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, fontFamily: 'Inter')),
                                        ),
                                        Text(DateFormat.yMMMd().format(tip.createdAt), style: const TextStyle(fontSize: 11, color: AppTheme.outline, fontFamily: 'Inter')),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(tip.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, fontFamily: 'Inter'), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 4),
                                    Text(tip.content, style: const TextStyle(fontSize: 14, color: AppTheme.onSurfaceVariant, fontFamily: 'Inter'), maxLines: 2, overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
            if (_showSheet)
              GestureDetector(
                onTap: () => setState(() => _showSheet = false),
                child: Container(color: Colors.black26),
              ),
            if (_showSheet)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                child: Container(
                  margin: EdgeInsets.only(top: MediaQuery.of(context).size.height * 0.3),
                  decoration: const BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Column(
                        children: [
                          Container(width: 48, height: 4, decoration: BoxDecoration(color: AppTheme.outlineVariant, borderRadius: BorderRadius.circular(2))),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('New Tip', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
                              IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _showSheet = false)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: ListView(
                              children: [
                                TextField(controller: _titleCtrl, decoration: const InputDecoration(hintText: 'Enter a concise title', labelText: 'Title')),
                                const SizedBox(height: 16),
                                const Text('Category', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.onSurfaceVariant, fontFamily: 'Inter')),
                                const SizedBox(height: 8),
                                SizedBox(
                                  height: 36,
                                  child: ListView(
                                    scrollDirection: Axis.horizontal,
                                    children: _cats.map((c) {
                                      final sel = _newCategory == c;
                                      return GestureDetector(
                                        onTap: () => setState(() => _newCategory = c),
                                        child: Container(
                                          margin: const EdgeInsets.only(right: 8),
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: sel ? AppTheme.secondaryContainer : AppTheme.surfaceContainerLowest,
                                            borderRadius: BorderRadius.circular(999),
                                            border: Border.all(color: sel ? AppTheme.primaryContainer : AppTheme.outline),
                                          ),
                                          child: Text(c, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, fontFamily: 'Inter', color: sel ? AppTheme.primaryContainer : AppTheme.onSurfaceVariant)),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                TextField(controller: _contentCtrl, maxLines: 5, decoration: const InputDecoration(hintText: 'Write your tip here...', labelText: 'Note Content')),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: _saveTip,
                                    icon: const Icon(Icons.save),
                                    label: const Text('Save Tip'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
