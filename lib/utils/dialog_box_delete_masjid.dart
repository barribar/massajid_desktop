import 'package:flutter/material.dart';

import '../models/masjid_models.dart';
import '../repositories/masjid_repository.dart';
import '../widgets/confirm_delete_dialog.dart';

class DialogBoxDeleteMasjid extends StatelessWidget {
  final Masjid masjid;
  final VoidCallback? onMasjidDeleted;

  const DialogBoxDeleteMasjid({
    super.key,
    required this.masjid,
    this.onMasjidDeleted,
  });

  @override
  Widget build(BuildContext context) {
    return ConfirmDeleteDialog(
      title: 'حذف المسجد',
      message: 'هل أنت متأكد من حذف المسجد : ${masjid.nomAr} ؟',
      onConfirm: () async {
        await MasjidRepository().deleteMasjid(masjid.id!);
      },
      onDone: onMasjidDeleted,
    );
  }
}
