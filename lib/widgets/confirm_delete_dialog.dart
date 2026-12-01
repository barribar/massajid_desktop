import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'dialog_icon.dart';

/// Boîte de dialogue de confirmation de suppression.
class ConfirmDeleteDialog extends StatefulWidget {
  final String title;
  final String message;
  final Future<void> Function() onConfirm;
  final VoidCallback? onDone;

  const ConfirmDeleteDialog({
    super.key,
    required this.title,
    required this.message,
    required this.onConfirm,
    this.onDone,
  });

  @override
  State<ConfirmDeleteDialog> createState() => _ConfirmDeleteDialogState();
}

class _ConfirmDeleteDialogState extends State<ConfirmDeleteDialog> {
  bool _loading = false;

  Future<void> _confirm() async {
    setState(() => _loading = true);
    try {
      await widget.onConfirm();
      widget.onDone?.call();
      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const DialogIcon(icon: Icons.delete_outline_rounded),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.title,
              textAlign: TextAlign.start,
              style: const TextStyle(fontFamily: 'Reem_Kufi'),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: Text(
          widget.message,
          style: const TextStyle(fontFamily: 'Reem_Kufi', height: 1.6),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: _loading ? null : () => Navigator.of(context).pop(),
          child: const Text(
            'إلغاء',
            style: TextStyle(fontFamily: 'Reem_Kufi'),
          ),
        ),
        FilledButton.icon(
          onPressed: _loading ? null : _confirm,
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          icon: _loading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.delete_rounded, size: 18),
          label: const Text(
            'حذف',
            style: TextStyle(fontFamily: 'Reem_Kufi'),
          ),
        ),
      ],
    );
  }
}
