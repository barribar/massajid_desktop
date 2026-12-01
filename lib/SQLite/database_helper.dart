 import 'dart:io';
 import 'package:flutter/services.dart';
 import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper{

  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  static Future<Database> _initDatabase() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final path = join(documentsDir.path, 'massajid.db');
    print("📂 ----- Base SQLite stockée ici : $path -----");

    // Vérifie si la DB existe déjà
    final exists = await File(path).exists();
    final dbPath = await getDatabasesPath();
    print("📂 ----- Base SQLite stockée ici : $dbPath -----");
    if (!exists) {
      print('🔹 Copie de la base massajid.db depuis assets...');
      // Copie depuis assets vers le dossier local
      final data = await rootBundle.load('assets/massajid.db');
      final bytes = data.buffer.asUint8List();
      await File(path).writeAsBytes(bytes, flush: true);
    } else {
      //print('✅ ----- Base SQLite déjà existante. -----');
    }

    return await openDatabase(path, readOnly: false);
  }
  

  // //Database connection
  // Future<Database> init()async{
  //   final databasePath = await getApplicationDocumentsDirectory();
  //   final path = "${databasePath.path}/$databaseName";
  //   return openDatabase(path,version: 1,onCreate: (db,version)async{
  //
  //     //Tables
  //     await db.execute(accountTbl);
  //
  //   });
  // }

  //CRUD Methods

  // //Get
  // Future<List<RegionsJson>> getRegions()async{
  //   final Database db = await _initDatabase();
  //   List<Map<String,Object?>> result = await db.query(
  //       'massajid_app_regions', orderBy: 'nomFr ASC');
  //   return result.map((e) => RegionsJson.fromMap(e)).toList();
  // }
  //
  //
  //
  // //Insert
  // Future<int> insertRegion(RegionsJson region)async{
  //   final Database db = await _initDatabase();
  //   return db.insert("regions", region.toMap());
  // }
  //
  // //Update
  // Future<int> updateRegion(String nomFr, String nomAr, int id )async{
  //   final Database db = await _initDatabase();
  //   return db.rawUpdate("update massajid_app_regions set nomFr = ?, nomAr = ? where id = ?",[nomFr, nomAr, id]);
  // }
  //
  // //Delete
  // Future<int> deleteRegion(int id)async{
  //   final Database db = await _initDatabase();
  //   return db.delete("massajid_app_regions",where: "id = ?",whereArgs: [id]);
  // }
  //
  // Future<List<RegionsJson>> filter(String keyword)async{
  //   final Database db = await _initDatabase();
  //   List<Map<String,Object?>> result = await db.rawQuery("select * from massajid_app_regions where nomFr LIKE ? OR NomAr LIKE ?",["%$keyword%","%$keyword%"]);
  //   return result.map((e) => RegionsJson.fromMap(e)).toList();
  // }

 }