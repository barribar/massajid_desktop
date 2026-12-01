import '../db/db_helper.dart';
import 'package:sqflite/sqflite.dart';
import '../models/image_masjid_models.dart';

class ImageMasjidRepository {
  // CREATE
  Future<int> insertImageMasjid(ImageMasjid imageMasjid) async {
    final db = await DBHelper.database;
    return await db.insert(
      'massajid_app_images',
      imageMasjid.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // READ ALL
  Future<List<ImageMasjid>> getAllImagesMasjid() async {
    final db = await DBHelper.database;
    final res = await db.query('massajid_app_images', orderBy: 'masjid_id ASC');
    return res.map((r) => ImageMasjid.fromMap(r)).toList();
  }

  // READ ONE BY ID
  Future<ImageMasjid?> getImageMasjidById(int id) async {
    final db = await DBHelper.database;
    final res = await db.query(
      'massajid_app_images',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (res.isNotEmpty) return ImageMasjid.fromMap(res.first);
    return null;
  }

  // UPDATE
  Future<int> updateImageMasjid(ImageMasjid imageMasjid) async {
    final db = await DBHelper.database;
    return await db.update(
      'massajid_app_images',
      imageMasjid.toMap(),
      where: 'id = ?',
      whereArgs: [imageMasjid.id],
    );
  }

  // DELETE
  Future<int> deleteImageMasjid(int id) async {
    final db = await DBHelper.database;
    return await db.delete(
      'massajid_app_images',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 🔹 Compter le nombre d’images d’un masjid
  Future<int> getImageMasjidCount(int masjidId) async {
    final db = await DBHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS count FROM massajid_app_images WHERE masjid_id = ?',
      [masjidId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<ImageMasjid>> getImagesMasjidByMasjidId(int masjidId) async {
    final db = await DBHelper.database;
    final result = await db.query(
      'massajid_app_images',
      where: 'masjid_id = ?',
      whereArgs: [masjidId],
    );
    return result.map((e) => ImageMasjid.fromMap(e)).toList();
  }

  // Future<List<String>> getImagesByMasjid(int masjidId, String imageDir) async {
  //   final db = await DBHelper.database;
  //
  //   // Récupérer toutes les images pour ce masjid
  //   final result = await db.query(
  //     'massajid_app_images',
  //     where: 'masjid_id = ?',
  //     whereArgs: [masjidId],
  //   );
  //
  //   if (result.isEmpty) {
  //     print("⚠️ Aucune image trouvée pour masjid_id=$masjidId");
  //     return [];
  //   }
  //
  //   // Nettoyage du chemin
  //   String cleanDir = imageDir.replaceAll('\\', '/');
  //   if (!cleanDir.endsWith('/')) cleanDir = "$cleanDir/";
  //
  //   const baseUrl = "https://github.com/barribar/massajid_images/blob/main/images/";
  //
  //   // Construire la liste d'URLs complètes
  //   List<String> urls = result.map((row) {
  //     final imageName = (row['njpg'] ?? row['image_path'] ?? '').toString();
  //     if (imageName.isEmpty) return '';
  //
  //     // Ajoute .jpg si absent
  //     final fixedName = imageName.endsWith('.jpg') ? imageName : '$imageName.jpg';
  //
  //     final url = "$baseUrl$cleanDir$fixedName?raw=true";
  //     print("📸 URL générée : $url");
  //     return url;
  //   }).where((url) => url.isNotEmpty).toList();
  //
  //   return urls;
  // }

  Future<List<String>> getImagesMasjidByMasjid(
    int masjidId,
    String imageDir,
  ) async {
    final db = await DBHelper.database;
    final result = await db.query(
      'massajid_app_images',
      where: 'masjid_id = ?',
      whereArgs: [masjidId],
    );

    if (result.isEmpty) {
      return [];
    }

    // 🧹 Nettoyage complet du chemin
    String cleanDir = imageDir
        .replaceAll('\\', '/')
        .replaceAll('\n', '') // ✅ retire les retours à la ligne
        .replaceAll('\r', '') // ✅ retire les retours chariot (Windows)
        .replaceAll('  ', ' ') // ✅ évite les doubles espaces
        .trim(); // ✅ supprime espaces au début et fin

    if (!cleanDir.endsWith('/')) cleanDir = "$cleanDir/";

    const baseUrl =
        "https://github.com/barribar/massajid_images/blob/main/images/";

    List<String> urls = result
        .map((row) {
          final njpg = row['njpg']?.toString().trim() ?? '';
          if (njpg.isEmpty) return '';
          final url = Uri.encodeFull("$baseUrl$cleanDir$njpg.jpg?raw=true");
          return url;
        })
        .where((url) => url.isNotEmpty)
        .toList();

    return urls;
  }
}
