// import 'package:flutter/material.dart';
// import '../models/image_masjid_models.dart';
// import '../repositories/image_masjid_repository.dart';
//
//
// class ImagesMasjidPage extends StatefulWidget {
//   final void Function(ImageMasjid)? onImageMasjidSelected;
//
//
//
//   final int masjidId;
//   final String masjidName;
//   final VoidCallback? onBack;
//
//   const ImagesMasjidPage({
//     super.key,
//     required this.masjidId,
//     required this.masjidName,
//     this.onBack,
//     this.onImageMasjidSelected,
//   });
//
//   @override
//   State<ImagesMasjidPage> createState() => _ImagesMasjidPageState();
// }
//
// class _ImagesMasjidPageState extends State<ImagesMasjidPage> {
//   final ImageMasjidRepository _repository = ImageMasjidRepository();
//   late Future<List<Map<String, dynamic>>> _imagesMasjidWithCount;
//
//   @override
//   void initState() {
//     super.initState();
//     _imagesMasjidWithCount = _loadImagesMasjidWithCounts();
//   }
//
//   Future<List<Map<String, dynamic>>> _loadImagesMasjidWithCounts() async {
//
//     final imagesMasjid = await _repository.getImagesMasjidByMasjidId(widget.masjidId);
//
//     List<Map<String, dynamic>> data = [];
//
//     for (var imageMasjid in imagesMasjid) {
//       final count = await _repository.getImageMasjidCount(imageMasjid.id);
//       data.add({'imageMasjid': imageMasjid, 'count': count});
//     }
//     return data;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//
//       body: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // 🔙 Bouton retour + titre
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Row(
//               children: [
//                 if (widget.onBack != null)
//                   ElevatedButton.icon(
//                     onPressed: widget.onBack,
//                     icon: const Icon(Icons.arrow_back),
//                     label: const Text("الرجوع إلى المساجد"),
//                     style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
//                   ),
//                 const SizedBox(width: 16),
//                 // ✅ Texte centré horizontalement
//                 Expanded(
//                   child: Text(
//                     " صور : ${widget.masjidName}",
//                     style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//
//           // 🔽 Liste des images
//           Expanded(
//             child: FutureBuilder<List<Map<String, dynamic>>>(
//               future: _imagesMasjidWithCount,
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(child: CircularProgressIndicator());
//                 }
//                 if (snapshot.hasError) {
//                   return Center(child: Text('Erreur : ${snapshot.error}'));
//                 }
//
//                 final imagesMasjid = snapshot.data!;
//                 return GridView.builder(
//                   padding: const EdgeInsets.all(16),
//                   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                     crossAxisCount: 6,
//                     mainAxisSpacing: 16,
//                     crossAxisSpacing: 16,
//                     childAspectRatio: 0.75,
//                   ),
//                   itemCount: imagesMasjid.length,
//                   itemBuilder: (context, index) {
//                     final imageMasjid = imagesMasjid[index]['imageMasjid'] as ImageMasjid;
//                     final count = imagesMasjid[index]['count'] as int;
//                     return GestureDetector(
//                       onTap: () {
//                         if (widget.onImageMasjidSelected != null) {
//                           widget.onImageMasjidSelected!(imageMasjid);
//                         }
//                       },
//                       child: Card(
//                         elevation: 4,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(15),
//                         ),
//                         clipBehavior: Clip.antiAlias,
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.stretch,
//                           children: [
//                             // Expanded(
//                             //   child: imageMasjid.njpg != null && imageMasjid.njpg!.isNotEmpty
//                             //       ? imageMasjid.network(
//                             //     "https://github.com/barribar/massajid_images/blob/main/${imageMasjid.njpg}?raw=true",
//                             //     errorBuilder: (context, error, stackTrace) =>
//                             //         imageMasjid.asset('assets/images/placeholder.png'),
//                             //   )
//                             //       : imageMasjid.asset('assets/images/placeholder.png'),
//                             // ),
//                             Padding(
//                               padding: const EdgeInsets.all(30.0),
//                               child: Column(
//                                 children: [
//                                   Text(imageMasjid.nomId as String,
//                                       style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10),
//                                       textAlign: TextAlign.center,
//                                       overflow: TextOverflow.ellipsis),
//                                   // Text(image.nomFr,
//                                   //     style: const TextStyle(color: Colors.grey, fontSize: 14),
//                                   //     textAlign: TextAlign.center,
//                                   //     overflow: TextOverflow.ellipsis),
//                                   const SizedBox(height: 6),
//                                   Text("عدد الصور : $count",
//                                       style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//
//       //Boutton ADD IMAGE
//       floatingActionButton: Align(
//         alignment: Alignment.bottomRight,
//         child: Padding(
//           padding: const EdgeInsets.only(right: 16),
//           child: FloatingActionButton.extended(
//             onPressed: () {
//               print("Ajouter une image");
//             },
//             label: const Text("إضافة صورة جديدة"),
//             icon: const Icon(Icons.add),
//             backgroundColor: Colors.green,
//           ),
//         ),
//       ),
//
//     );
//   }
// }