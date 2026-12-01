import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Copie assets/massajid.db dans le dossier de données de l'utilisateur
/// au premier lancement, et renvoie le chemin de cette copie.
Future<String> ensureDefaultDbPath() async {
  final dir = await getApplicationSupportDirectory();
  await Directory(dir.path).create(recursive: true);
  final dbPath = p.join(dir.path, 'massajid.db');

  if (!await File(dbPath).exists()) {
    final data = await rootBundle.load('assets/massajid.db');
    await File(dbPath).writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
  }
  return dbPath;
}