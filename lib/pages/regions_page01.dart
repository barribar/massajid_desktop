import 'package:flutter/material.dart';
import 'package:contextmenu/contextmenu.dart';

import '../models/region_models.dart';
import '../repositories/region_repository.dart';
import '../theme/app_theme.dart';
import '../utils/dialog_box_add_region.dart';
import '../utils/dialog_box_edit_region.dart';
import '../utils/dialog_box_delete_region.dart';
import '../widgets/entity_card.dart';
import '../widgets/state_views.dart';

class RegionsPage extends StatefulWidget {
  final void Function(Region)? onRegionSelected;
  final VoidCallback? onRegionAdded;

  const RegionsPage({
    super.key,
    this.onRegionSelected,
    this.onRegionAdded,
  });

  @override
  State<RegionsPage> createState() => _RegionsPageState();
}

class _RegionsPageState extends State<RegionsPage> {
  RegionRepository? _repository;

  late Future<List<Map<String, dynamic>>> _regionsWithCount;

  @override
  void initState() {
    super.initState();
    _regionsWithCount = _loadRegionsWithCounts();
  }

  void createNewRegion() {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return DialogBoxAddRegion(onRegionAdded: () {
          setState(() {
            _regionsWithCount = _loadRegionsWithCounts();
          });
          widget.onRegionAdded?.call();
        });
      },
    );
  }

  Future<List<Map<String, dynamic>>> _loadRegionsWithCounts() async {
    _repository ??= RegionRepository();
    final regions = await _repository!.getAllRegions();
    final counts = await _repository!.getAllProvinceCounts();
    return regions
        .map((r) => {'region': r, 'count': counts[r.id] ?? 0})
        .toList();
  }

  void _editRegion(Region region) {
    showDialog(
      context: context,
      builder: (_) => DialogBoxEditRegion(
        region: region,
        onRegionUpdated: () {
          setState(() {
            _regionsWithCount = _loadRegionsWithCounts();
          });
        },
      ),
    );
  }

  void _deleteRegion(Region region) {
    showDialog(
      context: context,
      builder: (_) => DialogBoxDeleteRegion(
        region: region,
        onRegionDeleted: () {
          setState(() {
            _regionsWithCount = _loadRegionsWithCounts();
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _regionsWithCount,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return ErrorView(error: snapshot.error);
          }

          final regions = snapshot.data ?? [];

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
                  countLabel: '${regions.length} جهات',
                  countIcon: Icons.map_outlined,
                  trailing: FilledButton.icon(
                    onPressed: createNewRegion,
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text(
                      'إضافة جهة',
                      style: TextStyle(
                        fontFamily: 'Reem_Kufi',
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: regions.isEmpty
                      ? EmptyState(
                          title: 'لا توجد جهات بعد',
                          subtitle:
                              'ابدأ بإضافة جهة جديدة لبناء شجرة المساجد.',
                          action: FilledButton.icon(
                            onPressed: createNewRegion,
                            icon: const Icon(Icons.add_rounded),
                            label: const Text(
                              'إضافة جهة',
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
                          itemCount: regions.length,
                          itemBuilder: (context, index) {
                            final region =
                                regions[index]['region'] as Region;
                            final count = regions[index]['count'] as int;

                            return ContextMenuArea(
                              builder: (context) => [
                                ListTile(
                                  leading: const Icon(
                                    Icons.add,
                                    color: AppColors.success,
                                  ),
                                  title: const Text('إضافة جهة'),
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    createNewRegion();
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.edit_outlined,
                                    color: AppColors.gold,
                                  ),
                                  title: const Text('تعديل الجهة'),
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    _editRegion(region);
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppColors.danger,
                                  ),
                                  title: const Text('حذف الجهة'),
                                  onTap: () {
                                    Navigator.of(context).pop();
                                    _deleteRegion(region);
                                  },
                                ),
                              ],
                              child: EntityCard(
                                titleAr: region.nomAr,
                                titleFr: region.nomFr,
                                badgeLabel: '$count',
                                badgeIcon: Icons.account_balance_outlined,
                                imageUrl: region.image != null &&
                                        region.image!.isNotEmpty
                                    ? 'https://github.com/barribar/massajid_images/blob/main/${region.image}?raw=true'
                                    : null,
                                onTap: () =>
                                    widget.onRegionSelected?.call(region),
                                actionHint: 'عرض العمالات',
                              ),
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
