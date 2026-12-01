import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

Future<void> importImagesFromDirectory(BuildContext context, String directoryPath, Database db) async {
  final directory = Directory(directoryPath);
  if (!directory.existsSync()) {
    _showAlert(context, '📁 Le répertoire n’existe pas', directoryPath);
    return;
  }

  final imageFiles = directory
      .listSync()
      .whereType<File>()
      .where((file) => file.path.endsWith('.jpg') || file.path.endsWith('.png'))
      .toList();

  if (imageFiles.isEmpty) {
    _showAlert(context, '📂 Aucun fichier image trouvé', 'Le dossier est vide ou ne contient pas de .jpg/.png');
    return;
  }

  int success = 0;
  int failed = 0;
  int skipped = 0;

  for (final file in imageFiles) {
    final filename = file.uri.pathSegments.last;
    final masjidId = _extractMasjidId(filename);

    if (masjidId == null) {
      skipped++;
      continue;
    }

    try {
      await db.insert(
        'massajid_app_images',
        {
          'masjid_id': masjidId,
          'njpg': filename,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
      success++;
    } catch (e) {
      failed++;
    }
  }

  _showAlert(
    context,
    '✅ Importation terminée',
    'Images insérées : $success\nIgnorées (ID introuvable) : $skipped\nErreurs : $failed',
  );
}

int? _extractMasjidId(String filename) {
  final regex = RegExp(r'masjid_(\d+)\.(jpg|png)');
  final match = regex.firstMatch(filename);
  if (match != null) {
    return int.tryParse(match.group(1)!);
  }
  return null;
}

void _showAlert(BuildContext context, String title, String message) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(title, style: const TextStyle(fontFamily: 'Reem_Kufi')),
      content: Text(message, style: const TextStyle(fontSize: 14)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('موافق'),
        ),
      ],
    ),
  );
}
