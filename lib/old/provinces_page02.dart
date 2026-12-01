// import 'package:flutter/material.dart';
// import '../repositories/province_repository.dart';
// import '../models/province_models.dart';
// import '../pages/provinces_page02.dart';
// import 'prefectures_page01.dart' show PrefecturesPage;
//
// class ProvincesPage extends StatefulWidget {
//   final int regionId;
//   final String regionName;
//
//   const ProvincesPage({
//     Key? key,
//     required this.regionId,
//     required this.regionName,
//   }) : super(key: key);
//
//   @override
//   State<ProvincesPage> createState() => _ProvincesPageState();
// }
//
// class _ProvincesPageState extends State<ProvincesPage> {
//   final ProvinceRepository _provinceRepository = ProvinceRepository();
//   late Future<List<Map<String, dynamic>>> _provincesFuture;
//
//   Future<List<Map<String, dynamic>>> _loadProvincesWithCounts() async {
//     final provinces = await _provinceRepository.getProvincesByRegion(widget.regionId);
//     List<Map<String, dynamic>> data = [];
//
//     for (var province in provinces) {
//       final count = await _provinceRepository.getPrefectureCount(province.id);
//       data.add({'province': province, 'count': count});
//     }
//
//     return data;
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     _provincesFuture = _loadProvincesWithCounts();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.regionName),
//         centerTitle: true,
//       ),
//       body: FutureBuilder<List<Map<String, dynamic>>>(
//         future: _provincesFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Erreur : ${snapshot.error}'));
//           } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
//             return const Center(child: Text('Aucune province trouvée'));
//           }
//
//           final provinces = snapshot.data!;
//           return GridView.builder(
//             padding: const EdgeInsets.all(16),
//             gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 2,
//               mainAxisSpacing: 16,
//               crossAxisSpacing: 16,
//               childAspectRatio: 0.75,
//             ),
//             itemCount: provinces.length,
//             itemBuilder: (context, index) {
//               final province = provinces[index]['province'] as Province;
//               final count = provinces[index]['count'] as int;
//               print("--------------------- Province : ${province.image ?? 'Rien'} ---------------------------");
//               return GestureDetector(
//                 // onTap: () {
//                 //   Navigator.push(
//                 //     context,
//                 //     MaterialPageRoute(
//                 //       builder: (_) => PrefecturesPage(
//                 //         provinceId: province.id,
//                 //         provinceName: province.nomFr,
//                 //       ),
//                 //     ),
//                 //   );
//                 // },
//                 child: Card(
//                   elevation: 4,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(15),
//                   ),
//                   clipBehavior: Clip.antiAlias,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.stretch,
//                     children: [
//                       Expanded(
//                         child: province.image != null && province.image!.isNotEmpty
//                             ? Image.network(
//                           "https://github.com/barribar/massajid_images/blob/main/${province.image!}?raw=true",
//                           //province.image!,
//                           //fit: BoxFit.cover,
//                           errorBuilder: (context, error, stackTrace) =>
//                               Image.asset(
//                                 'assets/images/placeholder.png',
//                                 //fit: BoxFit.cover,
//                               ),
//                         )
//                             : Image.asset(
//                           'assets/images/placeholder.png',
//                           //fit: BoxFit.cover,
//                         ),
//                       ),
//                       Padding(
//                         padding: const EdgeInsets.all(10.0),
//                         child: Column(
//                           children: [
//                             Text(
//                               province.nomAr,
//                               style: const TextStyle(
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 14,
//                               ),
//                               textAlign: TextAlign.center,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                             Text(
//                               province.nomFr,
//                               style: const TextStyle(
//                                 color: Colors.grey,
//                                 fontSize: 13,
//                               ),
//                               textAlign: TextAlign.center,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                             const SizedBox(height: 6),
//                             Text(
//                               "عدد المقاطعات - الدوائر : $count",
//                               style: const TextStyle(
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
