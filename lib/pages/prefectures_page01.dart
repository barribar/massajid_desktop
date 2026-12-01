import 'package:flutter/material.dart';
import 'package:massajid_desktop/utils/dialog_box_add_prefecture.dart';
import '../models/prefecture_models.dart';
import '../repositories/prefecture_repository.dart';
import '../theme/app_theme.dart';
import '../utils/dialog_box_delete_prefecture.dart';
import '../utils/dialog_box_edit_prefecture.dart';
import '../widgets/entity_card.dart';
import '../widgets/state_views.dart';

class PrefecturesPage extends StatefulWidget {
  final void Function(Prefecture)? onPrefectureSelected;
  final VoidCallback? onPrefectureAdded;

  final int provinceId;
  final String provinceName;
  final VoidCallback? onBack;

  const PrefecturesPage({
    super.key,
    required this.provinceId,
    required this.provinceName,
    this.onBack,
    this.onPrefectureSelected,
    this.onPrefectureAdded,
  });

  @override
  State<PrefecturesPage> createState() => _PrefecturesPageState();
}

class _PrefecturesPageState extends State<PrefecturesPage> {
  final PrefectureRepository _repository = PrefectureRepository();
  late Future<List<Map<String, dynamic>>> _prefecturesWithCount;

  @override
  void initState() {
    super.initState();
    _prefecturesWithCount = _loadPrefecturesWithCounts();
  }

  void createNewPrefecture() {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return DialogBoxAddPrefecture(
          provinceId: widget.provinceId,
          onPrefectureAdded: () {
            setState(() {
              _prefecturesWithCount = _loadPrefecturesWithCounts();
            });
            widget.onPrefectureAdded?.call();
          },
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _loadPrefecturesWithCounts() async {
    final prefectures =
        await _repository.getPrefecturesByProvinceId(widget.provinceId);

    List<Map<String, dynamic>> data = [];

    for (var prefecture in prefectures) {
      final count = await _repository.getMasjidCount(prefecture.id!);
      data.add({'prefecture': prefecture, 'count': count});
    }
    return data;
  }

  void _editPrefecture(Prefecture prefecture) {
    showDialog(
      context: context,
      builder: (_) => DialogBoxEditPrefecture(
        prefecture: prefecture,
        onPrefectureUpdated: () {
          setState(() {
            _prefecturesWithCount = _loadPrefecturesWithCounts();
          });
        },
      ),
    );
  }

  void _deletePrefecture(Prefecture prefecture) {
    showDialog(
      context: context,
      builder: (_) => DialogBoxDeletePrefecture(
        prefecture: prefecture,
        onPrefectureDeleted: () {
          setState(() {
            _prefecturesWithCount = _loadPrefecturesWithCounts();
          });
        },
      ),
    );
  }

  void _showContextMenu(Prefecture prefecture, Offset position) {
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
              Text('إضافة مقاطعة',
                  style: TextStyle(fontFamily: 'Reem_Kufi')),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'update',
          child: Row(
            children: [
              Icon(Icons.edit_outlined, color: AppColors.gold),
              SizedBox(width: 8),
              Text('تعديل المقاطعة',
                  style: TextStyle(fontFamily: 'Reem_Kufi')),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline_rounded, color: AppColors.danger),
              SizedBox(width: 8),
              Text('حذف المقاطعة',
                  style: TextStyle(fontFamily: 'Reem_Kufi')),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (value == 'add') {
        createNewPrefecture();
      } else if (value == 'update') {
        _editPrefecture(prefecture);
      } else if (value == 'delete') {
        _deletePrefecture(prefecture);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _prefecturesWithCount,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error);
          }

          final prefectures = snapshot.data ?? [];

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
                  backLabel: 'الرجوع إلى العمالات',
                  countLabel: '${prefectures.length} مقاطعات',
                  countIcon: Icons.location_on_outlined,
                  trailing: FilledButton.icon(
                    onPressed: createNewPrefecture,
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text(
                      'إضافة مقاطعة',
                      style: TextStyle(
                        fontFamily: 'Reem_Kufi',
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: prefectures.isEmpty
                      ? EmptyState(
                          title: 'لا توجد مقاطعات أو دوائر',
                          subtitle:
                              'أضف مقاطعة جديدة داخل هذه العمالة أو الإقليم.',
                          icon: Icons.location_city_outlined,
                          action: FilledButton.icon(
                            onPressed: createNewPrefecture,
                            icon: const Icon(Icons.add_rounded),
                            label: const Text(
                              'إضافة مقاطعة',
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
                          itemCount: prefectures.length,
                          itemBuilder: (context, index) {
                            final prefecture =
                                prefectures[index]['prefecture'] as Prefecture;
                            final count = prefectures[index]['count'] as int;

                            return EntityCard(
                              titleAr: prefecture.nomAr,
                              titleFr: prefecture.nomFr,
                              badgeLabel: '$count',
                              badgeIcon: Icons.mosque_outlined,
                              imageUrl: prefecture.image != null &&
                                      prefecture.image!.isNotEmpty
                                  ? 'https://github.com/barribar/massajid_images/blob/main/${prefecture.image}?raw=true'
                                  : null,
                              onTap: () => widget.onPrefectureSelected
                                  ?.call(prefecture),
                              onSecondaryTapDown: (details) =>
                                  _showContextMenu(
                                prefecture,
                                details.globalPosition,
                              ),
                              actionHint: 'عرض المساجد',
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
