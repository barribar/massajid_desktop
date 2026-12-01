import 'package:flutter/material.dart';
import '../../models/region_models.dart';
import '../../repositories/region_repository.dart';

class RegionsPage extends StatefulWidget {
  const RegionsPage({super.key});

  @override
  State<RegionsPage> createState() => _RegionsPageState();
}

class _RegionsPageState extends State<RegionsPage> {
  final RegionRepository _regionRepo = RegionRepository();
  List<Region> regions = [];
  Region? selectedRegion;

  @override
  void initState() {
    super.initState();
    _loadRegions();
  }

  Future<void> _loadRegions() async {
    final data = await _regionRepo.getAllRegions();
    setState(() {
      regions = data;
      selectedRegion = regions.isNotEmpty ? regions.first : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // 🔹 Barre supérieure avec logo, recherche, boutons
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Image.asset('assets/images/logo.png', width: 40),
                  const SizedBox(width: 12),
                  const SizedBox(
                    width: 280,
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'بحث عن مسجد في جهات المملكة',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ...[
                    'الرئيسية',
                    'الصفحة الرئيسية',
                    'إدارة المواقع',
                    'الدخول',
                    'إنشاء حساب',
                  ].map((label) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: SizedBox(
                      width: 160,
                      child: TextButton(
                        onPressed: () {
                          print('Bouton $label cliqué');
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(label),
                      ),
                    ),
                  )),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
          const Text('جهات المملكة المغربية', style: TextStyle(fontSize: 24)),

          // 🔹 Titre + Dropdown
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Les régions du royaume', style: TextStyle(fontSize: 18)),
                DropdownButton<Region>(
                  value: selectedRegion,
                  onChanged: (Region? newValue) {
                    setState(() {
                      selectedRegion = newValue;
                    });
                  },
                  items: regions.map((region) {
                    return DropdownMenuItem<Region>(
                      value: region,
                      child: Text(region.nomFr),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 🔹 Grille des régions
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 3,
              padding: const EdgeInsets.all(16),
              children: regions.map((region) {
                return Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        // Image.asset(
                        //   region.image,
                        //   width: 40,
                        //   errorBuilder: (context, error, stackTrace) {
                        //     return const Icon(Icons.image_not_supported, size: 40, color: Colors.grey);
                        //   },
                        // ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(region.nomAr, style: const TextStyle(fontSize: 16)),
                            Text(region.nomFr, style: const TextStyle(fontSize: 14)),
                            FutureBuilder<int>(
                              future: _regionRepo.getProvinceCount(region.id),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const Text('...');
                                }
                                return Text('${snapshot.data} : عدد المساجد');
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
