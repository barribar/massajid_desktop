import 'package:flutter/material.dart';

import '../models/province_models.dart';
import '../repositories/province_repository.dart';
import '../widgets/confirm_delete_dialog.dart';

class DialogBoxDeleteProvince extends StatelessWidget {
  final Province province;
  final VoidCallback? onProvinceDeleted;

  const DialogBoxDeleteProvince({
    super.key,
    required this.province,
    this.onProvinceDeleted,
  });

  @override
  Widget build(BuildContext context) {
    return ConfirmDeleteDialog(
      title: 'حذف العمالة أو الإقليم',
      message:
          'هل أنت متأكد من حذف العمالة أو الإقليم : ${province.nomAr} ؟',
      onConfirm: () async {
        await ProvinceRepository().deleteProvince(province.id);
      },
      onDone: onProvinceDeleted,
    );
  }
}
