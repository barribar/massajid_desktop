import 'package:sqflite/sqflite.dart';
import '../db/db_helper.dart';
import '../models/region_models.dart';

class RegionRepository {
  // ✅ Plus de late Database _db ni setDatabase()
  Future<Database> get _db async => await DBHelper.database;

  Future<int> insertRegion(Region region) async {
    final db = await _db;
    return await db.insert(
      'massajid_app_regions',
      region.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Region>> getAllRegions() async {
    final db = await _db;
    final res = await db.query('massajid_app_regions', orderBy: 'nomFr ASC');
    return res.map((r) => Region.fromMap(r)).toList();
  }

  Future<Region?> getRegionById(int id) async {
    final db = await _db;
    final res = await db.query('massajid_app_regions', where: 'id = ?', whereArgs: [id]);
    if (res.isNotEmpty) return Region.fromMap(res.first);
    return null;
  }

  Future<int> updateRegion(Region region) async {
    final db = await _db;
    return await db.update(
      'massajid_app_regions',
      region.toMap(),
      where: 'id = ?',
      whereArgs: [region.id],
    );
  }

  Future<int> deleteRegion(int? id) async {
    final db = await _db;
    return await db.delete(
      'massajid_app_regions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> getProvinceCount(int? regionId) async {
    if (regionId == null) return 0;
    final db = await _db;
    final res = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM massajid_app_provinces WHERE region_id = ?',
        [regionId],
      ),
    );
    return res ?? 0;
  }

  Future<List<Map<String, dynamic>>> getProvincesByRegionId(int regionId) async {
    final db = await _db;
    return await db.query(
      'massajid_app_provinces',
      where: 'region_id = ?',
      whereArgs: [regionId],
    );
  }

  Future<Map<int, int>> getAllProvinceCounts() async {
  final db = await _db;
  final result = await db.rawQuery(
    'SELECT region_id, COUNT(*) as count FROM massajid_app_provinces GROUP BY region_id'
  );
  return { for (var row in result) row['region_id'] as int: row['count'] as int };
}
}