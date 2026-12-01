import 'package:flutter/material.dart';
import '../models/region_models.dart';
import '../repositories/region_repository.dart';
import '../widgets/confirm_delete_dialog.dart';

class DialogBoxDeleteRegion extends StatelessWidget {
  final Region region;
  final VoidCallback? onRegionDeleted;

  const DialogBoxDeleteRegion({
    super.key,
    required this.region,
    this.onRegionDeleted,
  });

  @override
  Widget build(BuildContext context) {
    return ConfirmDeleteDialog(
      title: 'حذف الجهة',
      message: 'هل أنت متأكد من حذف الجهة : ${region.nomAr} ؟',
      onConfirm: () async {
        await RegionRepository().deleteRegion(region.id);
      },
      onDone: onRegionDeleted,
    );
  }
}
