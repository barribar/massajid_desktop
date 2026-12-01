// province_repository.dart
import '../db/db_helper.dart';
import 'package:sqflite/sqflite.dart';
import '../models/province_models.dart'; // Assurez-vous d'importer la classe Province

class ProvinceRepository {


  // CREATE
  Future<int> insertProvince(Province province) async {
  final db = await DBHelper.database;
  return await db.insert(
  'massajid_app_provinces',
    province.toMap(),
  conflictAlgorithm: ConflictAlgorithm.replace,
  );
  }

  // READ ALL
  Future<List<Province>> getAllProvinces() async {
  final db = await DBHelper.database;
  final res = await db.query('massajid_app_provinces', orderBy: 'nomFr ASC');
  return res.map((r) => Province.fromMap(r)).toList();
  }

  // READ ONE BY ID
  Future<Province?> getProvinceById(int id) async {
  final db = await DBHelper.database;
  final res = await db.query(
  'massajid_app_provinces',
  where: 'id = ?',
  whereArgs: [id],
  );
  if (res.isNotEmpty) return Province.fromMap(res.first);
  return null;
  }

  // UPDATE
  Future<int> updateProvince(Province province) async {
  final db = await DBHelper.database;
  return await db.update(
  'massajid_app_provinces',
    province.toMap(),
  where: 'id = ?',
  whereArgs: [province.id],
  );
  }

  // DELETE
  Future<int> deleteProvince(int? id) async {
  final db = await DBHelper.database;
  return await db.delete(
  'massajid_app_provinces',
  where: 'id = ?',
  whereArgs: [id],
  );
  }

  Future<List<Province>> getProvincesByRegionId(int regionId) async {
    final db = await DBHelper.database;
    final result = await db.query(
      'massajid_app_provinces',
      where: 'region_id = ?',
      whereArgs: [regionId],
    );
    return result.map((e) => Province.fromMap(e)).toList();
  }

  // // 🔹 Récupérer les provinces d'une région donnée
  // Future<List<Province>> getProvincesByRegion(int regionId) async {
  //   final db = await DBHelper.database;
  //   final List<Map<String, dynamic>> maps = await db.query(
  //     'massajid_app_provinces',
  //     where: 'region_id = ?',
  //     whereArgs: [regionId],
  //   );
  //   return List.generate(maps.length, (i) => Province.fromMap(maps[i]));
  // }

  Future<int> getPrefectureCount(int provinceId) async {
    final db = await DBHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM massajid_app_prefectures WHERE province_id = ?',
      [provinceId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

}

