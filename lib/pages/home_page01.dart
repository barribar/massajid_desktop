import 'package:flutter/material.dart';
import 'package:massajid_desktop/models/masjid_models.dart';
import 'package:massajid_desktop/models/prefecture_models.dart';
import 'package:massajid_desktop/models/province_models.dart';
import 'package:massajid_desktop/models/region_models.dart';
import 'package:massajid_desktop/pages/masjid_search_page01.dart';
import 'package:massajid_desktop/pages/regions_page01.dart';
import 'package:massajid_desktop/pages/provinces_page01.dart';
import 'package:massajid_desktop/repositories/region_repository.dart';
import 'package:massajid_desktop/pages/prefectures_page01.dart';
import 'package:massajid_desktop/pages/masjids_page01.dart';
import 'package:massajid_desktop/pages/images_masjid_page01.dart';

import '../models/page_title_models.dart';
import '../theme/app_theme.dart';
import '../widgets/app_background.dart';

class HomePage extends StatefulWidget {
  final String dbPath;

  const HomePage({super.key, required this.dbPath});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final RegionRepository _regionRepo = RegionRepository();

  List<Region> regions = [];
  Region? selectedRegion;
  Province? selectedProvince;
  Prefecture? selectedPrefecture;
  Masjid? selectedMasjid;

  final ValueNotifier<PageTitleModel> currentTitle =
      ValueNotifier(PageTitleModel('جهات المملكة المغربية', 'Les régions du royaume'));

  final TextEditingController searchController = TextEditingController();
  String _searchQuery = '';

  late List<Map<String, dynamic>> menuButtons;

  @override
  void initState() {
    super.initState();
    menuButtons = buildMenuButtons(refreshHome);
    _setup();
  }

  @override
  void dispose() {
    searchController.dispose();
    currentTitle.dispose();
    super.dispose();
  }

  Future<void> _setup() async {
    // ✅ DBHelper gère la DB automatiquement
    final data = await _regionRepo.getAllRegions();
    if (!mounted) return;
    setState(() {
      regions = data;
    });
  }

  void refreshHome() {
    setState(() {
      selectedRegion = null;
      selectedProvince = null;
      selectedPrefecture = null;
      selectedMasjid = null;
      _searchQuery = '';
      searchController.clear();
      currentTitle.value =
          PageTitleModel('جهات المملكة المغربية', 'Les régions du royaume');
    });
  }

  void _selectRegion(Region region) {
    setState(() {
      selectedRegion = region;
      selectedProvince = null;
      selectedPrefecture = null;
      selectedMasjid = null;
      currentTitle.value = PageTitleModel(
        'العمالات والأقاليم',
        'Provinces et préfectures',
        extraAr: region.nomAr,
        extraFr: region.nomFr,
      );
    });
  }

  void _selectProvince(Province province) {
    setState(() {
      selectedProvince = province;
      selectedPrefecture = null;
      selectedMasjid = null;
      currentTitle.value = PageTitleModel(
        'المقاطعات والدوائر',
        'Préfectures et arrondissements',
        extraAr: province.nomAr,
        extraFr: province.nomFr,
      );
    });
  }

  void _selectPrefecture(Prefecture prefecture) {
    setState(() {
      selectedPrefecture = prefecture;
      selectedMasjid = null;
      currentTitle.value = PageTitleModel(
        'المساجد',
        'Mosquées',
        extraAr: prefecture.nomAr,
        extraFr: prefecture.nomFr,
      );
    });
  }

  void _selectMasjid(Masjid masjid) {
    setState(() {
      selectedMasjid = masjid;
      currentTitle.value = PageTitleModel(
        'صور المسجد',
        'Galerie de la mosquée',
        extraAr: masjid.nomAr,
        extraFr: masjid.nomFr,
      );
    });
  }

  void _search(String query) {
    final value = query.trim();
    setState(() {
      _searchQuery = value;
      selectedRegion = null;
      selectedProvince = null;
      selectedPrefecture = null;
      selectedMasjid = null;
      if (value.isEmpty) {
        currentTitle.value =
            PageTitleModel('جهات المملكة المغربية', 'Les régions du royaume');
      } else {
        currentTitle.value = PageTitleModel(
          'نتائج البحث',
          'Résultats de la recherche',
          extraAr: value,
        );
      }
    });
  }

  void _clearSearch() {
    searchController.clear();
    setState(() {
      _searchQuery = '';
      currentTitle.value =
          PageTitleModel('جهات المملكة المغربية', 'Les régions du royaume');
    });
  }

  List<Map<String, dynamic>> buildMenuButtons(VoidCallback refreshHome) {
    return [
      {
        'label': 'القائمة الرئيسية',
        'icon': Icons.home_rounded,
        'onPressed': refreshHome,
      },
      {
        'label': 'إدارة المواقع',
        'icon': Icons.location_city_rounded,
        'onPressed': () {},
      },
      {
        'label': 'الدخول',
        'icon': Icons.login_rounded,
        'onPressed': () {},
      },
      {
        'label': 'إنشاء حساب',
        'icon': Icons.person_add_alt_1_rounded,
        'onPressed': () {},
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AppBackground(
        child: Column(
          children: [
            _buildTopBar(),
            ValueListenableBuilder<PageTitleModel>(
              valueListenable: currentTitle,
              builder: (context, title, _) {
                return _buildBanner(title);
              },
            ),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Colors.white),
        boxShadow: [
          BoxShadow(
            color: AppColors.emeraldDark.withValues(alpha: 0.07),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppGradients.gold,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                ),
                padding: const EdgeInsets.all(3),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/logo.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.mosque_rounded,
                      color: AppColors.emerald,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'مساجد المغرب',
                  style: TextStyle(
                    fontFamily: 'Reem_Kufi',
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.emeraldDark,
                  ),
                ),
                Text(
                  'Massajid Desktop',
                  style: TextStyle(
                    fontSize: 10.5,
                    letterSpacing: 1.6,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 28),
            SizedBox(
              width: 340,
              child: TextField(
                controller: searchController,
                textInputAction: TextInputAction.search,
                onChanged: (_) => setState(() {}),
                onSubmitted: _search,
                decoration: InputDecoration(
                  hintText: 'بحث عن مسجد في جهات المملكة',
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'مسح',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: _clearSearch,
                        ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(
                      color: AppColors.emerald,
                      width: 1.6,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            ...List.generate(menuButtons.length, (index) {
              final item = menuButtons[index];
              return Padding(
                padding: const EdgeInsets.only(left: 8),
                child: _NavButton(
                  label: item['label'] as String,
                  icon: item['icon'] as IconData,
                  filled: index == 0,
                  onPressed: item['onPressed'] as VoidCallback,
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildBanner(PageTitleModel title) {
    final showRegionSelector =
        selectedRegion == null && _searchQuery.isEmpty;

    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: AppGradients.primary,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.emeraldDark.withValues(alpha: 0.25),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: ClipRRect(
              child: MoroccanPattern(
                color: Color(0x14FFFFFF),
                step: 54,
              ),
            ),
          ),
          Row(
            children: [
              Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.6),
                  ),
                ),
                child: const Icon(
                  Icons.mosque_rounded,
                  color: AppColors.goldLight,
                  size: 34,
                ),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: Text(
                        title.titleAr,
                        key: ValueKey(title.titleAr),
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontFamily: 'Reem_Kufi',
                          fontSize: 28,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: Text(
                        title.titleFr,
                        key: ValueKey(title.titleFr),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ),
                    if (title.extraAr != null || title.extraFr != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: AppColors.goldLight,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              [
                                if (title.extraAr != null) title.extraAr!,
                                if (title.extraFr != null) title.extraFr!,
                              ].join('  •  '),
                              style: const TextStyle(
                                fontFamily: 'Reem_Kufi',
                                fontSize: 12.5,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (showRegionSelector) ...[
                const SizedBox(width: AppSpacing.lg),
                _RegionSelector(
                  regions: regions,
                  selected: selectedRegion,
                  onChanged: (region) {
                    if (region != null) _selectRegion(region);
                  },
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_searchQuery.isNotEmpty) {
      return MasjidSearchPage(query: _searchQuery, onClear: _clearSearch);
    }

    if (selectedRegion == null) {
      return RegionsPage(
        onRegionSelected: _selectRegion,
        onRegionAdded: () => _setup(),
      );
    }

    if (selectedProvince == null) {
      return ProvincesPage(
        regionId: selectedRegion!.id!,
        regionName: selectedRegion!.nomAr,
        onBack: () {
          setState(() {
            selectedRegion = null;
            currentTitle.value =
                PageTitleModel('جهات المملكة المغربية', 'Les régions du royaume');
          });
        },
        onProvinceSelected: _selectProvince,
      );
    }

    if (selectedPrefecture == null) {
      return PrefecturesPage(
        provinceId: selectedProvince!.id!,
        provinceName: selectedProvince!.nomAr,
        onBack: () {
          setState(() {
            selectedProvince = null;
            selectedPrefecture = null;
            currentTitle.value = PageTitleModel(
              'العمالات والأقاليم',
              'Provinces et préfectures',
              extraAr: selectedRegion!.nomAr,
              extraFr: selectedRegion!.nomFr,
            );
          });
        },
        onPrefectureSelected: _selectPrefecture,
      );
    }

    if (selectedMasjid == null) {
      return MasjidsPage(
        prefectureId: selectedPrefecture!.id!,
        prefectureName: selectedPrefecture!.nomAr,
        onBack: () {
          setState(() {
            selectedPrefecture = null;
            currentTitle.value = PageTitleModel(
              'المقاطعات والدوائر',
              'Préfectures et arrondissements',
              extraAr: selectedProvince!.nomAr,
              extraFr: selectedProvince!.nomFr,
            );
          });
        },
        onMasjidSelected: _selectMasjid,
      );
    }

    return ImagesMasjidPage(
      masjid: selectedMasjid!,
      onBack: () {
        setState(() {
          selectedMasjid = null;
          currentTitle.value = PageTitleModel(
            'المساجد',
            'Mosquées',
            extraAr: selectedPrefecture!.nomAr,
            extraFr: selectedPrefecture!.nomFr,
          );
        });
      },
    );
  }
}

class _NavButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onPressed;

  const _NavButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 17,
          color: filled ? Colors.white : AppColors.emeraldDark,
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Reem_Kufi',
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: filled ? Colors.white : AppColors.emeraldDark,
          ),
        ),
      ],
    );

    if (filled) {
      return FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.emerald,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        child: child,
      );
    }

    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      child: child,
    );
  }
}

class _RegionSelector extends StatelessWidget {
  final List<Region> regions;
  final Region? selected;
  final ValueChanged<Region?> onChanged;

  const _RegionSelector({
    required this.regions,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.md),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Region>(
          value: selected,
          isExpanded: true,
          borderRadius: BorderRadius.circular(AppRadius.md),
          icon: const Icon(
            Icons.expand_more_rounded,
            color: AppColors.emerald,
          ),
          hint: const Text(
            'انتقل إلى جهة',
            style: TextStyle(
              fontFamily: 'Reem_Kufi',
              fontSize: 13,
              color: AppColors.muted,
            ),
          ),
          items: regions.map((region) {
            return DropdownMenuItem<Region>(
              value: region,
              child: Text(
                region.nomAr,
                style: const TextStyle(
                  fontFamily: 'Reem_Kufi',
                  fontSize: 13.5,
                  color: AppColors.ink,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
