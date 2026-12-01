import 'package:flutter/material.dart';
import 'package:massajid_desktop/pages/images_masjid_page01.dart';

import '../models/masjid_models.dart';
import '../repositories/masjid_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/entity_card.dart';
import '../widgets/state_views.dart';

class MasjidSearchPage extends StatefulWidget {
  final String query;
  final VoidCallback onClear;

  const MasjidSearchPage({
    super.key,
    required this.query,
    required this.onClear,
  });

  @override
  State<MasjidSearchPage> createState() => _MasjidSearchPageState();
}

class _MasjidSearchPageState extends State<MasjidSearchPage> {
  final MasjidRepository _masjidRepo = MasjidRepository();
  List<Masjid> masjids = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _searchMasjids();
  }

  void _searchMasjids() async {
    final results =
        await _masjidRepo.searchMasjidsWithJoins(query: widget.query);
    if (!mounted) return;
    setState(() {
      masjids = results;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const LoadingView();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.emerald.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.emerald.withValues(alpha: 0.15),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.search_rounded,
                      size: 16,
                      color: AppColors.emerald,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${masjids.length} نتيجة',
                      style: const TextStyle(
                        fontFamily: 'Reem_Kufi',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.emeraldDark,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: widget.onClear,
                icon: const Icon(Icons.close_rounded, size: 18),
                label: const Text(
                  'مسح البحث',
                  style: TextStyle(fontFamily: 'Reem_Kufi'),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: masjids.isEmpty
                ? const EmptyState(
                    title: 'لا توجد نتائج مطابقة',
                    subtitle: 'جرّب البحث باسم آخر أو تحقق من الإملاء.',
                    icon: Icons.search_off_rounded,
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
                      final masjid = masjids[index];
                      final imagePath =
                          masjid.imageDir.replaceAll('\\', '/');

                      return EntityCard(
                        titleAr: masjid.nomAr,
                        titleFr: masjid.nomFr,
                        subtitle: [
                          if ((masjid.provinceNomAr ?? '').isNotEmpty)
                            masjid.provinceNomAr!,
                          if ((masjid.prefectureNomAr ?? '').isNotEmpty)
                            masjid.prefectureNomAr!,
                        ].join(' • '),
                        badgeLabel: masjid.regionNomAr,
                        badgeIcon: Icons.map_outlined,
                        imageUrl: imagePath.isEmpty
                            ? null
                            : 'https://github.com/barribar/massajid_images/blob/main/images/${imagePath}01.jpg?raw=true',
                        actionHint: 'عرض الصور',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ImagesMasjidPage(masjid: masjid),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
