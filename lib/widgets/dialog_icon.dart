import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Petite icône dorée utilisée dans les en-têtes de boîtes de dialogue.
class DialogIcon extends StatelessWidget {
  final IconData icon;
  final double size;

  const DialogIcon({
    super.key,
    required this.icon,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppGradients.gold,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.52),
    );
  }
}
