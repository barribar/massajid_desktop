import 'package:flutter/material.dart';

import '../models/prefecture_models.dart';
import '../repositories/prefecture_repository.dart';
import '../widgets/confirm_delete_dialog.dart';

class DialogBoxDeletePrefecture extends StatelessWidget {
  final Prefecture prefecture;
  final VoidCallback? onPrefectureDeleted;

  const DialogBoxDeletePrefecture({
    super.key,
    required this.prefecture,
    this.onPrefectureDeleted,
  });

  @override
  Widget build(BuildContext context) {
    return ConfirmDeleteDialog(
      title: 'حذف المقاطعة',
      message: 'هل أنت متأكد من حذف المقاطعة : ${prefecture.nomAr} ؟',
      onConfirm: () async {
        await PrefectureRepository().deletePrefecture(prefecture.id!);
      },
      onDone: onPrefectureDeleted,
    );
  }
}
