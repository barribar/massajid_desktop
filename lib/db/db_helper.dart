import 'dart:io';
//import 'package:flutter/services.dart';
//import 'package:path/path.dart';
//import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';


/// 🔹 Choisit la bonne factory selon la plateforme
DatabaseFactory getDatabaseFactory() {
  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    return databaseFactoryFfi;
  } else {
    return databaseFactory;
  }
}

class DBHelper {
  static Database? _db;
  static String? _dbPath;

  /// 🔹 Définit le chemin choisi dynamiquement
  static void setDatabasePath(String path) {
    _dbPath = path;
    _db = null; // réinitialise la DB si le chemin change
  }

  /// 🔹 Retourne la DB ouverte
  static Future<Database> get database async {
    if (_db != null) return _db!;

    if (_dbPath == null) {
      throw Exception(
          '❌ DBHelper: Aucun chemin de base de données défini. Appelez setDatabasePath() avant d’utiliser la DB.');
    }

    final dbFile = File(_dbPath!);
    if (!dbFile.existsSync()) {
      throw Exception('❌ DBHelper: Fichier SQLite introuvable : $_dbPath');
    }

    final dbFactory = getDatabaseFactory();
    _db = await dbFactory.openDatabase(_dbPath!);
    return _db!;
  }
}