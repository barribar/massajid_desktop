import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class MyButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool secondary;
  final IconData? icon;

  const MyButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.secondary = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final label = Text(
      text,
      style: const TextStyle(
        fontFamily: 'Reem_Kufi',
        fontWeight: FontWeight.w600,
      ),
    );

    if (secondary) {
      return OutlinedButton(
        onPressed: onPressed,
        child: label,
      );
    }

    if (icon != null) {
      return FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: label,
      );
    }

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(backgroundColor: AppColors.emerald),
      child: label,
    );
  }
}
