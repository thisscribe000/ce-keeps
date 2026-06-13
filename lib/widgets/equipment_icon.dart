import 'package:flutter/material.dart';
import 'package:ce_keeps/core/theme/app_theme.dart';

class EquipmentAvatar extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color? backgroundColor;

  const EquipmentAvatar({
    super.key,
    required this.icon,
    this.size = 48,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppTheme.secondaryContainer.withAlpha(60),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: AppTheme.primary, size: size * 0.5),
    );
  }
}

Map<String, IconData> categoryIcons = {
  'Audio': Icons.volume_up,
  'Lighting': Icons.lightbulb,
  'Video': Icons.videocam,
  'Staging': Icons.layers,
  'Cabling': Icons.settings_input_component,
  'Other': Icons.more_horiz,
};
