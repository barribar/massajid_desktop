import 'dart:io';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../pages/base_chooser_page.dart';
import '../db/default_db.dart'; // adapte le chemin selon l'emplacement de ton main.dart
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
  }

  final defaultDbPath = await ensureDefaultDbPath();
  runApp(MyApp(defaultDbPath: defaultDbPath));
}

class MyApp extends StatelessWidget {
  final String defaultDbPath;
  const MyApp({super.key, required this.defaultDbPath});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Massajid Desktop',
      theme: AppTheme.light(),
      home: BaseChooserPage(defaultDbPath: defaultDbPath),
      builder: (context, child) {
        return Directionality(textDirection: TextDirection.rtl, child: child!);
      },
    );
  }
}
