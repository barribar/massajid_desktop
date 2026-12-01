import 'package:flutter/material.dart';
import '../models/masjid_models.dart';
import '../repositories/masjid_repository.dart';

class MasjidSearchPage extends StatefulWidget {
  final String query;

  const MasjidSearchPage({super.key, required this.query});

  @override
  State<MasjidSearchPage> createState() => _MasjidSearchPageState();
}

class _MasjidSearchPageState extends State<MasjidSearchPage> {
  final TextEditingController searchController = TextEditingController();
  final MasjidRepository _masjidRepo = MasjidRepository();

  List<Masjid> masjids = [];

  @override
  void initState() {
    super.initState();
    searchController.text = widget.query;
    _searchMasjids(); // 🔍 Recherche automatique à l’ouverture
  }

  void _searchMasjids() async {
    final query = searchController.text.trim();

    final results = await _masjidRepo.searchMasjids(
      query: query,
      prefectureId: null, // Tu peux ajouter un filtre plus tard
    );

    setState(() {
      masjids = results;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("بحث عن مسجد"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              decoration: const InputDecoration(
                hintText: 'اكتب اسم المسجد',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _searchMasjids(),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _searchMasjids,
              child: const Text("بحث"),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: masjids.isEmpty
                  ? const Center(
                child: Text(
                  "لا توجد نتائج مطابقة",
                  style: TextStyle(fontFamily: 'Reem_Kufi'),
                ),
              )
                  : ListView.builder(
                itemCount: masjids.length,
                itemBuilder: (context, index) {
                  final masjid = masjids[index];
                  return ListTile(
                    title: Text(masjid.nomAr, style: const TextStyle(fontFamily: 'Reem_Kufi')),
                    subtitle: Text(masjid.nomFr),
                    trailing: Text("ID: ${masjid.id}"),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
