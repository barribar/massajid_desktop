import 'package:sqflite/sqflite.dart';
import '../db/db_helper.dart';
import '../models/masjid_models.dart';

class MasjidRepository {
  Future<Database> get _db async => await DBHelper.database; // ✅

  Future<int> insertMasjid(Masjid masjid) async {
    final db = await _db;
    return await db.insert(
      'massajid_app_masjid',
      masjid.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Masjid>> getAllMasjids() async {
    final db = await _db;
    final res = await db.query('massajid_app_masjid', orderBy: 'nomFr ASC');
    return res.map((r) => Masjid.fromMap(r)).toList();
  }

  Future<Masjid?> getMasjidById(int id) async {
    final db = await _db;
    final res = await db.query(
      'massajid_app_masjid',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (res.isNotEmpty) return Masjid.fromMap(res.first);
    return null;
  }

  Future<int> updateMasjid(Masjid masjid) async {
    final db = await _db;
    return await db.update(
      'massajid_app_masjid',
      masjid.toMap(),
      where: 'id = ?',
      whereArgs: [masjid.id],
    );
  }

  Future<int> deleteMasjid(int id) async {
    final db = await _db;
    return await db.delete(
      'massajid_app_masjid',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Masjid>> getMasjidsByPrefecture(int prefectureId) async {
    final db = await _db;
    final maps = await db.query(
      'massajid_app_masjid',
      where: 'prefecture_id = ?',
      whereArgs: [prefectureId],
    );
    return List.generate(maps.length, (i) => Masjid.fromMap(maps[i]));
  }

  Future<int> getImageCount(int masjidId) async {
    final db = await _db;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM massajid_app_images WHERE masjid_id = ?',
      [masjidId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<Masjid>> getMasjidsByPrefectureId(int prefectureId) async {
    final db = await _db;
    final result = await db.query(
      'massajid_app_masjid',
      where: 'prefecture_id = ?',
      whereArgs: [prefectureId],
    );
    return result.map((e) => Masjid.fromMap(e)).toList();
  }

  Future<List<Masjid>> searchMasjids({
    required String query,
    int? prefectureId,
  }) async {
    final db = await _db;
    final where = <String>[];
    final args = <dynamic>[];
    if (query.isNotEmpty) {
      where.add('(nomFr LIKE ? OR nomAr LIKE ?)');
      args.add('%$query%');
      args.add('%$query%');
    }
    if (prefectureId != null) {
      where.add('prefecture_id = ?');
      args.add(prefectureId);
    }
    final result = await db.query(
      'massajid_app_masjid',
      where: where.join(' AND '),
      whereArgs: args,
      orderBy: 'nomAr ASC',
    );
    return result.map((e) => Masjid.fromMap(e)).toList();
  }

  Future<List<Masjid>> searchMasjidsWithJoins({required String query}) async {
    final db = await _db;
    final result = await db.rawQuery(
      '''
      SELECT
        m.id, m.nomFr, m.nomAr, m.image_dir, m.prefecture_id,
        p.nomAr AS prefecture_nom_ar,
        pr.nomAr AS province_nom_ar,
        r.nomAr AS region_nom_ar
      FROM massajid_app_masjid m
      JOIN massajid_app_prefectures p ON m.prefecture_id = p.id
      JOIN massajid_app_provinces pr ON p.province_id = pr.id
      JOIN massajid_app_regions r ON pr.region_id = r.id
      WHERE m.nomAr LIKE ?
      ORDER BY r.nomAr, pr.nomAr, p.nomAr
    ''',
      ['%$query%'],
    );
    return result.map((map) => Masjid.fromMap(map)).toList();
  }
}
