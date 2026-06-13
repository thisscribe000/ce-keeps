import 'package:flutter/material.dart';
import 'package:ce_keeps/core/theme/app_theme.dart';

class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showProfile;

  const GlassAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.showProfile = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface.withAlpha(200),
        border: const Border(
          bottom: BorderSide(color: AppTheme.outlineVariant, width: 0.5),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                leading ??
                    const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(Icons.menu, color: AppTheme.primary),
                    ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primary,
                    fontFamily: 'Inter',
                    letterSpacing: -0.01,
                  ),
                ),
                const Spacer(),
                if (actions != null) ...actions!,
                if (showProfile)
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.outlineVariant),
                    ),
                    child: const Icon(Icons.person, size: 18, color: AppTheme.secondary),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BottomNav extends StatelessWidget {
  final int currentIndex;

  const BottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface.withAlpha(200),
        border: const Border(
          top: BorderSide(color: AppTheme.outlineVariant, width: 0.5),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(index: 0, currentIndex: currentIndex, icon: Icons.dashboard, label: 'Home'),
              _NavItem(index: 1, currentIndex: currentIndex, icon: Icons.inventory_2, label: 'Inventory'),
              _NavItem(index: 2, currentIndex: currentIndex, icon: Icons.event, label: 'Shows'),
              _NavItem(index: 3, currentIndex: currentIndex, icon: Icons.lightbulb, label: 'Tips'),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final int index;
  final int currentIndex;
  final IconData icon;
  final String label;

  const _NavItem({
    required this.index,
    required this.currentIndex,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = index == currentIndex;
    return GestureDetector(
      onTap: () => _navigate(context, index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.secondaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? AppTheme.primary : AppTheme.secondary,
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? AppTheme.primary : AppTheme.secondary,
                fontFamily: 'Inter',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigate(BuildContext context, int i) {
    switch (i) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(context, '/', (_) => false);
      case 1:
        Navigator.pushNamedAndRemoveUntil(context, '/inventory', (_) => false);
      case 2:
        Navigator.pushNamedAndRemoveUntil(context, '/shows', (_) => false);
      case 3:
        Navigator.pushNamedAndRemoveUntil(context, '/tips', (_) => false);
    }
  }
}
