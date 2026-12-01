import 'package:flutter/material.dart';
import 'package:massajid_desktop/utils/dialog_box_add_province.dart';
import '../models/province_models.dart';
import '../repositories/province_repository.dart';
import '../theme/app_theme.dart';
import '../utils/dialog_box_delete_province.dart';
import '../utils/dialog_box_edit_province.dart';
import '../widgets/entity_card.dart';
import '../widgets/state_views.dart';

class ProvincesPage extends StatefulWidget {
  final void Function(Province)? onProvinceSelected;
  final VoidCallback? onProvinceAdded;

  final int regionId;
  final String regionName;
  final VoidCallback? onBack;

  const ProvincesPage({
    super.key,
    required this.regionId,
    required this.regionName,
    this.onBack,
    this.onProvinceSelected,
    this.onProvinceAdded,
  });

  @override
  State<ProvincesPage> createState() => _ProvincesPageState();
}

class _ProvincesPageState extends State<ProvincesPage> {
  final ProvinceRepository _repository = ProvinceRepository();
  late Future<List<Map<String, dynamic>>> _provincesWithCount;

  @override
  void initState() {
    super.initState();
    _provincesWithCount = _loadProvincesWithCounts();
  }

  void createNewProvince() {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return DialogBoxAddProvince(
          regionId: widget.regionId,
          onProvinceAdded: () {
            setState(() {
              _provincesWithCount = _loadProvincesWithCounts();
            });
            widget.onProvinceAdded?.call();
          },
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _loadProvincesWithCounts() async {
    final provinces = await _repository.getProvincesByRegionId(widget.regionId);

    List<Map<String, dynamic>> data = [];

    for (var province in provinces) {
      final count = await _repository.getPrefectureCount(province.id!);
      data.add({'province': province, 'count': count});
    }
    return data;
  }

  void _editProvince(Province province) {
    showDialog(
      context: context,
      builder: (_) => DialogBoxEditProvince(
        province: province,
        onProvinceUpdated: () {
          setState(() {
            _provincesWithCount = _loadProvincesWithCounts();
          });
        },
      ),
    );
  }

  void _deleteProvince(Province province) {
    showDialog(
      context: context,
      builder: (_) => DialogBoxDeleteProvince(
        province: province,
        onProvinceDeleted: () {
          setState(() {
            _provincesWithCount = _loadProvincesWithCounts();
          });
        },
      ),
    );
  }

  void _showContextMenu(Province province, Offset position) {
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
              Text('إضافة عمالة او اقليم',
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
              Text('تعديل العمالة او اقليم',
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
              Text('حذف العمالة او اقليم',
                  style: TextStyle(fontFamily: 'Reem_Kufi')),
            ],
          ),
        ),
      ],
    ).then((value) {
      if (value == 'add') {
        createNewProvince();
      } else if (value == 'update') {
        _editProvince(province);
      } else if (value == 'delete') {
        _deleteProvince(province);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _provincesWithCount,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error);
          }

          final provinces = snapshot.data ?? [];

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
                  backLabel: 'الرجوع إلى الجهات',
                  countLabel: '${provinces.length} عمالات',
                  countIcon: Icons.account_tree_outlined,
                  trailing: FilledButton.icon(
                    onPressed: createNewProvince,
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text(
                      'إضافة عمالة',
                      style: TextStyle(
                        fontFamily: 'Reem_Kufi',
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: provinces.isEmpty
                      ? EmptyState(
                          title: 'لا توجد عمالات أو أقاليم',
                          subtitle:
                              'أضف عمالة أو إقليماً جديداً داخل هذه الجهة.',
                          icon: Icons.account_balance_outlined,
                          action: FilledButton.icon(
                            onPressed: createNewProvince,
                            icon: const Icon(Icons.add_rounded),
                            label: const Text(
                              'إضافة عمالة',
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
                          itemCount: provinces.length,
                          itemBuilder: (context, index) {
                            final province =
                                provinces[index]['province'] as Province;
                            final count = provinces[index]['count'] as int;

                            return EntityCard(
                              titleAr: province.nomAr,
                              titleFr: province.nomFr,
                              badgeLabel: '$count',
                              badgeIcon: Icons.apartment_outlined,
                              imageUrl: province.image != null &&
                                      province.image!.isNotEmpty
                                  ? 'https://github.com/barribar/massajid_images/blob/main/${province.image}?raw=true'
                                  : null,
                              onTap: () => widget.onProvinceSelected
                                  ?.call(province),
                              onSecondaryTapDown: (details) =>
                                  _showContextMenu(
                                province,
                                details.globalPosition,
                              ),
                              actionHint: 'عرض المقاطعات',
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
