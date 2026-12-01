import 'package:flutter/material.dart';
import '../models/masjid_models.dart';
import '../repositories/masjid_repository.dart';
import '../theme/app_theme.dart';
import '../utils/dialog_box_add_masjid.dart';
import '../utils/dialog_box_delete_masjid.dart';
import '../utils/dialog_box_edit_masjid.dart';
import '../widgets/entity_card.dart';
import '../widgets/state_views.dart';

class MasjidsPage extends StatefulWidget {
  final void Function(Masjid)? onMasjidSelected;
  final VoidCallback? onMasjidAdded;

  final int prefectureId;
  final String prefectureName;
  final VoidCallback? onBack;

  const MasjidsPage({
    super.key,
    required this.prefectureId,
    required this.prefectureName,
    this.onBack,
    this.onMasjidSelected,
    this.onMasjidAdded,
  });

  @override
  State<MasjidsPage> createState() => _MasjidsPageState();
}

class _MasjidsPageState extends State<MasjidsPage> {
  final MasjidRepository _repository = MasjidRepository();
  late Future<List<Map<String, dynamic>>> _masjidsWithCount;

  @override
  void initState() {
    super.initState();
    _masjidsWithCount = _loadMasjidsWithCounts();
  }

  void createNewMasjid() {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return DialogBoxAddMasjid(
          prefectureId: widget.prefectureId,
          onMasjidAdded: () {
            setState(() {
              _masjidsWithCount = _loadMasjidsWithCounts();
            });
            widget.onMasjidAdded?.call();
          },
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _loadMasjidsWithCounts() async {
    final masjids =
        await _repository.getMasjidsByPrefectureId(widget.prefectureId);

    List<Map<String, dynamic>> data = [];

    for (var masjid in masjids) {
      final count = await _repository.getImageCount(masjid.id!);
      data.add({'masjid': masjid, 'count': count});
    }
    return data;
  }

  void _editMasjid(Masjid masjid) {
    showDialog(
      context: context,
      builder: (_) => DialogBoxEditMasjid(
        masjid: masjid,
        onMasjidUpdated: () {
          setState(() {
            _masjidsWithCount = _loadMasjidsWithCounts();
          });
        },
      ),
    );
  }

  void _deleteMasjid(Masjid masjid) {
    showDialog(
      context: context,
      builder: (_) => DialogBoxDeleteMasjid(
        masjid: masjid,
        onMasjidDeleted: () {
          setState(() {
            _masjidsWithCount = _loadMasjidsWithCounts();
          });
        },
      ),
    );
  }

  void _showContextMenu(Masjid masjid, Offset position) {
    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx,
        position.dy,
      ),
      items: [
        const PopupMenuItem(
          value: 'add',
          child: Row(
            children: [
              Icon(Icons.add, color: AppColors.success),
              SizedBox(width: 8),
              Text('إضافة مسجد', style: TextStyle(fontFamily: 'Reem_Kufi')),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'update',
          child: Row(
            children: [
              Icon(Icons.edit_outlined, color: AppColors.gold),
              SizedBox(width: 8),
              Text('تعديل المسجد', style: TextStyle(fontFamily: 'Reem_Kufi')),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline_rounded, color: AppColors.danger),
              SizedBox(width: 8),
              Text('حذف المسجد', style: TextStyle(fontFamily: 'Reem_Kufi')),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (value == 'add') {
        createNewMasjid();
      } else if (value == 'update') {
        _editMasjid(masjid);
      } else if (value == 'delete') {
        _deleteMasjid(masjid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _masjidsWithCount,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error);
          }

          final masjids = snapshot.data ?? [];

          return Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              children: [
                PageToolbar(
                  onBack: widget.onBack,
                  backLabel: 'الرجوع إلى المقاطعات',
                  countLabel: '${masjids.length} مساجد',
                  countIcon: Icons.mosque_outlined,
                  trailing: FilledButton.icon(
                    onPressed: createNewMasjid,
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text(
                      'إضافة مسجد',
                      style: TextStyle(
                        fontFamily: 'Reem_Kufi',
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: masjids.isEmpty
                      ? EmptyState(
                          title: 'لا توجد مساجد بعد',
                          subtitle:
                              'أضف مسجداً جديداً لهذه المقاطعة أو الدائرة.',
                          icon: Icons.mosque_outlined,
                          action: FilledButton.icon(
                            onPressed: createNewMasjid,
                            icon: const Icon(Icons.add_rounded),
                            label: const Text(
                              'إضافة مسجد',
                              style: TextStyle(fontFamily: 'Reem_Kufi'),
                            ),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.only(bottom: 12),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 250,
                            mainAxisExtent: 285,
                            mainAxisSpacing: 20,
                            crossAxisSpacing: 20,
                          ),
                          itemCount: masjids.length,
                          itemBuilder: (context, index) {
                            final masjid =
                                masjids[index]['masjid'] as Masjid;
                            final count = masjids[index]['count'] as int;
                            final imagePath =
                                masjid.imageDir.replaceAll('\\', '/');

                            return EntityCard(
                              titleAr: masjid.nomAr,
                              titleFr: masjid.nomFr,
                              badgeLabel: '$count',
                              badgeIcon: Icons.photo_library_outlined,
                              imageUrl: imagePath.isEmpty
                                  ? null
                                  : 'https://github.com/barribar/massajid_images/blob/main/images/${imagePath}01.jpg?raw=true',
                              onTap: () =>
                                  widget.onMasjidSelected?.call(masjid),
                              onSecondaryTapDown: (details) =>
                                  _showContextMenu(
                                masjid,
                                details.globalPosition,
                              ),
                              actionHint: 'عرض الصور',
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
