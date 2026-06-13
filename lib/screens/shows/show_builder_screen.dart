import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ce_keeps/core/theme/app_theme.dart';
import 'package:ce_keeps/core/constants/app_constants.dart';
import 'package:ce_keeps/models/show_item.dart';
import 'package:ce_keeps/providers/show_provider.dart';

class ShowBuilderScreen extends ConsumerStatefulWidget {
  const ShowBuilderScreen({super.key});

  @override
  ConsumerState<ShowBuilderScreen> createState() => _ShowBuilderScreenState();
}

class _ShowBuilderScreenState extends ConsumerState<ShowBuilderScreen> {
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 7));
  String? _venue;
  bool _loading = false;
  List<Map<String, dynamic>> _suggestions = [];
  final Set<String> _selected = {};
  final Map<String, int> _qtys = {};

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    if (_titleCtrl.text.trim().isEmpty) return;
    setState(() => _loading = true);
    final r = await ref.read(showProvider.notifier).getAISuggestions(
          showTitle: _titleCtrl.text.trim(),
          notes: _notesCtrl.text.trim().isNotEmpty ? _notesCtrl.text.trim() : null,
        );
    setState(() {
      _loading = false;
      _suggestions = r;
      _selected.clear();
      _qtys.clear();
      for (final s in r) {
        _selected.add(s['name'] as String);
        _qtys[s['name'] as String] = (s['quantity'] as int?) ?? 1;
      }
    });
  }

  void _create() {
    final items = _suggestions.where((s) => _selected.contains(s['name'])).map((s) {
      final cat = ItemCategory.values.firstWhere((c) => c.name == (s['category'] as String? ?? 'other'), orElse: () => ItemCategory.other);
      return ShowItem(itemId: (s['name'] as String).toLowerCase().replaceAll(' ', '-'), itemName: s['name'] as String, category: cat, quantity: _qtys[s['name']] ?? 1);
    }).toList();
    ref.read(showProvider.notifier).addShow(title: _titleCtrl.text.trim(), eventDate: _date, venue: _venue, notes: _notesCtrl.text.trim().isNotEmpty ? _notesCtrl.text.trim() : null, items: items);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Show created!')));
    Navigator.pop(context);
  }

  IconData _catIcon(String? cat) => switch (cat) {
    'audio' => Icons.volume_up,
    'lighting' => Icons.lightbulb,
    'video' => Icons.videocam,
    'staging' => Icons.layers,
    'cabling' => Icons.settings_input_component,
    _ => Icons.more_horiz,
  };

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
                      IconButton(icon: const Icon(Icons.menu, color: AppTheme.primaryContainer), onPressed: () => Navigator.pop(context)),
                      const SizedBox(width: 8),
                      const Text('CE Keeps', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppTheme.primaryContainer, fontFamily: 'Inter', letterSpacing: -0.01)),
                      const Spacer(),
                      Container(width: 36, height: 36, decoration: BoxDecoration(color: AppTheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppTheme.outlineVariant)), child: const Icon(Icons.person, size: 18, color: AppTheme.secondary)),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppTheme.tertiaryContainer, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.outlineVariant.withAlpha(50))),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppTheme.onTertiaryContainer, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.auto_awesome, color: AppTheme.tertiaryContainer, size: 20)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('AI Assistant', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.onPrimaryContainer, fontFamily: 'Inter')),
                              const SizedBox(height: 4),
                              const Text('Tell us about your upcoming event and our AI will suggest the optimal equipment kit.', style: TextStyle(fontSize: 14, color: AppTheme.onPrimaryContainer, fontFamily: 'Inter')),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: AppTheme.surfaceContainerLowest, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.outlineVariant)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Show Details', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
                        const SizedBox(height: 16),
                        _Field(label: 'Show Title', child: TextField(controller: _titleCtrl, decoration: const InputDecoration(hintText: 'e.g. Summer Gala 2024'))),
                        const SizedBox(height: 12),
                        _Field(label: 'Date', child: InkWell(
                          onTap: () async {
                            final p = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
                            if (p != null) setState(() => _date = p);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(color: AppTheme.surfaceContainerLow, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.outlineVariant)),
                            child: Row(children: [
                              const Icon(Icons.calendar_today, color: AppTheme.outline, size: 20),
                              const SizedBox(width: 12),
                              Text('${_date.month}/${_date.day}/${_date.year}', style: const TextStyle(fontSize: 16, fontFamily: 'Inter')),
                            ]),
                          ),
                        )),
                        const SizedBox(height: 12),
                        _Field(label: 'Venue (Optional)', child: TextField(onChanged: (v) => _venue = v.isEmpty ? null : v, decoration: const InputDecoration(hintText: 'e.g. Metropolitan Hall'))),
                        const SizedBox(height: 12),
                        _Field(label: 'Notes (Optional)', child: TextField(controller: _notesCtrl, maxLines: 3, decoration: const InputDecoration(hintText: 'Specific requirements...'))),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _loading ? null : _generate,
                            icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.onPrimaryContainer)) : const Icon(Icons.auto_fix_high),
                            label: Text(_loading ? 'Thinking...' : 'Generate Equipment List'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_loading)
                    Container(
                      margin: const EdgeInsets.only(top: 20),
                      padding: const EdgeInsets.all(40),
                      decoration: BoxDecoration(color: AppTheme.surfaceContainerLow, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.outlineVariant, style: BorderStyle.solid)),
                      child: const Column(
                        children: [
                          Icon(Icons.autorenew, size: 48, color: AppTheme.primaryContainer),
                          SizedBox(height: 16),
                          Text('Thinking...', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.primaryContainer, fontFamily: 'Inter')),
                          SizedBox(height: 8),
                          Text('Analyzing inventory and show history', style: TextStyle(color: AppTheme.secondary, fontFamily: 'Inter')),
                        ],
                      ),
                    ),
                  if (_suggestions.isNotEmpty && !_loading) ...[
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Text('Suggested Equipment', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: AppTheme.secondaryContainer, borderRadius: BorderRadius.circular(999)),
                              child: Text('${_selected.length} Items', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, fontFamily: 'Inter')),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ..._suggestions.map((s) {
                      final name = s['name'] as String;
                      final sel = _selected.contains(name);
                      final qty = _qtys[name] ?? 1;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: sel ? AppTheme.primaryContainer.withAlpha(80) : AppTheme.outlineVariant),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Checkbox(
                                value: sel,
                                onChanged: (_) => setState(() { if (sel) { _selected.remove(name); } else { _selected.add(name); }}),
                                activeColor: AppTheme.primaryContainer,
                              ),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: AppTheme.surfaceContainerHigh, borderRadius: BorderRadius.circular(8)),
                                child: Icon(_catIcon(s['category'] as String?), size: 20, color: AppTheme.secondary),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, fontFamily: 'Inter')),
                                    if (s['reason'] != null)
                                      Text(s['reason'] as String, style: const TextStyle(fontSize: 12, color: AppTheme.secondary, fontFamily: 'Inter'), maxLines: 1, overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                              ),
                              Container(
                                decoration: BoxDecoration(color: AppTheme.secondaryContainer, borderRadius: BorderRadius.circular(8)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    GestureDetector(onTap: qty > 1 ? () => setState(() => _qtys[name] = qty - 1) : null, child: const Padding(padding: EdgeInsets.all(6), child: Icon(Icons.remove, size: 16, color: AppTheme.secondary))),
                                    Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: Text('$qty', style: const TextStyle(fontWeight: FontWeight.w700, fontFamily: 'Inter'))),
                                    GestureDetector(onTap: () => setState(() => _qtys[name] = qty + 1), child: const Padding(padding: EdgeInsets.all(6), child: Icon(Icons.add, size: 16, color: AppTheme.primaryContainer))),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _selected.isEmpty ? null : _create,
                        icon: const Icon(Icons.add_task),
                        label: Text('Create Show (${_selected.length} items)'),
                      ),
                    ),
                  ],
                  if (_suggestions.isEmpty && !_loading) ...[
                    const SizedBox(height: 60),
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(color: AppTheme.surfaceContainer, borderRadius: BorderRadius.circular(48)),
                            child: const Icon(Icons.explore, size: 40, color: AppTheme.outline),
                          ),
                          const SizedBox(height: 16),
                          const Text('Ready to build?', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.secondary, fontFamily: 'Inter')),
                          const SizedBox(height: 8),
                          const Text('Fill in the show details and AI will build your equipment list.', style: TextStyle(color: AppTheme.secondary, fontFamily: 'Inter')),
                        ],
                      ),
                    ),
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

class _Field extends StatelessWidget {
  final String label;
  final Widget child;
  const _Field({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.only(left: 4, bottom: 6), child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.secondary, fontFamily: 'Inter'))),
        child,
      ],
    );
  }
}
