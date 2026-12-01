// // lib/db/db_initializer.dart
// import 'dart:io';
// import 'package:sqflite/sqflite.dart';
// import 'package:sqflite_common_ffi/sqflite_ffi.dart';
// import 'package:flutter/foundation.dart'; // pour kIsWeb
//
// Future<void> initDatabaseFactory() async {
//   if (kIsWeb) {
//     // Pour le Web, à compléter plus tard si besoin
//     throw UnsupportedError('Le Web n’est pas encore supporté.');
//   } else if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
//     // ✅ Desktop
//     sqfliteFfiInit();
//     databaseFactory = databaseFactoryFfi;
//   } else {
//     // ✅ Android / iOS : rien à faire, sqflite fonctionne nativement
//   }
// }
