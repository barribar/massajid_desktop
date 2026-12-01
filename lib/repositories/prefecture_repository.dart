import 'package:sqflite/sqflite.dart';

import '../db/db_helper.dart';
import '../models/prefecture_models.dart';

class PrefectureRepository {

  // CREATE
  Future<int> insertPrefecture(Prefecture prefecture) async {
    final db = await DBHelper.database;
    return await db.insert(
      'massajid_app_prefectures',
      prefecture.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ ALL
  Future<List<Prefecture>> getAllPrefectures() async {
    final db = await DBHelper.database;
    final res = await db.query(
        'massajid_app_prefectures', orderBy: 'nomFr ASC');
    return res.map((r) => Prefecture.fromMap(r)).toList();
  }

  // READ ONE BY ID
  Future<Prefecture?> getPrefectureById(int id) async {
    final db = await DBHelper.database;
    final res = await db.query(
      'massajid_app_prefectures',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (res.isNotEmpty) return Prefecture.fromMap(res.first);
    return null;
  }

  // UPDATE
  Future<int> updatePrefecture(Prefecture prefecture) async {
    final db = await DBHelper.database;
    return await db.update(
      'massajid_app_prefectures',
      prefecture.toMap(),
      where: 'id = ?',
      whereArgs: [prefecture.id],
    );
  }

  // DELETE
  Future<int> deletePrefecture(int id) async {
    final db = await DBHelper.database;
    return await db.delete(
      'massajid_app_prefectures',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // 🔹 Récupérer les provinces d'une région donnée
  Future<List<Prefecture>> getPrefecturesByProvince(int provinceId) async {
    final db = await DBHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'massajid_app_prefectures',
      where: 'province_id = ?',
      whereArgs: [provinceId],
    );
    return List.generate(maps.length, (i) => Prefecture.fromMap(maps[i]));
  }

  // Future<int> getmasjidCount(int prefectureId) async {
  //   final db = await DBHelper.database;
  //   final result = await db.rawQuery(
  //     'SELECT COUNT(*) as count FROM massajid_app_masjid WHERE prefecture_id = ?',
  //     [prefectureId],
  //   );
  //   return Sqflite.firstIntValue(result) ?? 0;
  // }

  Future<int> getMasjidCount(int prefectureId) async {
    final db = await DBHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM massajid_app_masjid WHERE prefecture_id = ?',
      [prefectureId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }



  Future<List<Prefecture>> getPrefecturesByProvinceId(int provinceId) async {
    final db = await DBHelper.database;
    final result = await db.query(
      'massajid_app_prefectures',
      where: 'province_id = ?',
      whereArgs: [provinceId],
    );
    return result.map((e) => Prefecture.fromMap(e)).toList();
  }
}
