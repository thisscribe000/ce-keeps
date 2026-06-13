import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ce_keeps/core/theme/app_theme.dart';
import 'package:ce_keeps/providers/inventory_provider.dart';
import 'package:ce_keeps/providers/show_provider.dart';
import 'package:ce_keeps/widgets/app_shell.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(inventoryProvider);
    final shows = ref.watch(showProvider);
    final total = items.length;
    final inUse = items.fold(0, (s, i) => s + i.inUse);
    final lowStock = items.where((i) => i.isLowStock).length;
    final upcoming = shows
        .where((s) => s.eventDate.isAfter(DateTime.now()))
        .toList()
      ..sort((a, b) => a.eventDate.compareTo(b.eventDate));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const GlassAppBar(title: 'CE Keeps'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
                children: [
                  _StatsRow(total: total, inUse: inUse, lowStock: lowStock),
                  const SizedBox(height: 24),
                  _QuickActions(),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Upcoming Shows',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppTheme.onSurface, fontFamily: 'Inter')),
                      TextButton(
                        onPressed: () => Navigator.pushNamed(context, '/shows'),
                        child: const Text('View All', style: TextStyle(color: AppTheme.primary, fontFamily: 'Inter')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...upcoming.take(3).map((s) => _ShowCard(
                        title: s.title,
                        date: '${s.eventDate.month}/${s.eventDate.day}/${s.eventDate.year}',
                        venue: s.venue ?? '',
                        progress: s.completionPercentage.round(),
                        total: s.totalItems,
                        packed: s.checkedItems,
                      )),
                  if (upcoming.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.outlineVariant),
                      ),
                      child: const Center(child: Text('No upcoming shows', style: TextStyle(color: AppTheme.secondary))),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final int total, inUse, lowStock;
  const _StatsRow({required this.total, required this.inUse, required this.lowStock});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(icon: Icons.inventory_2, value: '$total', label: 'Total Items', color: AppTheme.primary),
        const SizedBox(width: 8),
        _StatCard(icon: Icons.precision_manufacturing, value: '$inUse', label: 'In Use', color: AppTheme.tertiary),
        const SizedBox(width: 8),
        _StatCard(icon: Icons.warning, value: '$lowStock', label: 'Low Stock', color: AppTheme.error),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color color;
  const _StatCard({required this.icon, required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLow,
          border: Border.all(color: AppTheme.outlineVariant),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.onSurface, fontFamily: 'Inter')),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.secondary, fontFamily: 'Inter')),
          ],
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _ActionChip(icon: Icons.add, label: 'New Item', primary: true),
          const SizedBox(width: 8),
          _ActionChip(icon: Icons.list_alt, label: 'New Show List', primary: false),
          const SizedBox(width: 8),
          _ActionChip(icon: Icons.qr_code_scanner, label: 'Scan QR', primary: false),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool primary;
  const _ActionChip({required this.icon, required this.label, required this.primary});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: primary ? AppTheme.primaryContainer : AppTheme.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: primary ? AppTheme.onPrimary : AppTheme.primary),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: primary ? AppTheme.onPrimary : AppTheme.primary,
            fontFamily: 'Inter',
          )),
        ],
      ),
    );
  }
}

class _ShowCard extends StatelessWidget {
  final String title, date, venue;
  final int progress, total, packed;
  const _ShowCard({required this.title, required this.date, required this.venue, required this.progress, required this.total, required this.packed});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.onSurface, fontFamily: 'Inter')),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppTheme.tertiaryContainer.withAlpha(25),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppTheme.tertiaryContainer.withAlpha(50)),
                  ),
                  child: const Text('Planned', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, fontFamily: 'Inter', color: AppTheme.tertiaryContainer)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 14, color: AppTheme.secondary),
                const SizedBox(width: 6),
                Text(date, style: const TextStyle(fontSize: 12, color: AppTheme.secondary, fontFamily: 'Inter')),
                const SizedBox(width: 16),
                Icon(Icons.location_on, size: 14, color: AppTheme.secondary),
                const SizedBox(width: 6),
                Text(venue, style: const TextStyle(fontSize: 12, color: AppTheme.secondary, fontFamily: 'Inter')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: total > 0 ? packed / total : 0,
                      backgroundColor: AppTheme.surfaceContainerHighest,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
                      minHeight: 6,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Row(
                  children: [
                    const Icon(Icons.task_alt, size: 14, color: AppTheme.secondary),
                    const SizedBox(width: 4),
                    Text('$packed/$total', style: const TextStyle(fontSize: 12, color: AppTheme.secondary, fontFamily: 'Inter')),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
