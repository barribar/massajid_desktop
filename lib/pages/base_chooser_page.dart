import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../pages/home_page01.dart';
import '../db/db_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/app_background.dart';
import '../widgets/gradient_text.dart';

class BaseChooserPage extends StatefulWidget {
  final String defaultDbPath;
  const BaseChooserPage({super.key, required this.defaultDbPath});

  @override
  State<BaseChooserPage> createState() => _BaseChooserPageState();
}

class _BaseChooserPageState extends State<BaseChooserPage> {
  String? selectedPath;

  void _openDatabase(String path) {
    // ✅ Définit le chemin dynamique dans DBHelper
    DBHelper.setDatabasePath(path);

    // ⚡ Lance directement HomePage
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomePage(dbPath: path)),
    );
  }

  void _useDefaultDatabase() {
    final path = widget.defaultDbPath;
    if (!File(path).existsSync()) {
      _showAlert('Erreur', 'Base par défaut introuvable : $path');
      return;
    }
    setState(() => selectedPath = path);
    _openDatabase(path);
  }

  void _pickDatabase() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['db', 'sqlite', 'sqlite3'],
    );

    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);

      if (!file.existsSync()) {
        if (!mounted) return;
        _showAlert('Erreur', 'Fichier introuvable : ${file.path}');
        return;
      }

      setState(() => selectedPath = file.path);

      if (!mounted) return;
      _openDatabase(file.path);
    }
  }

  void _showAlert(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppGradients.primary),
        child: Stack(
          children: [
            const Positioned.fill(
              child: MoroccanPattern(
                color: Color(0x12FFFFFF),
                step: 72,
              ),
            ),
            Positioned(
              top: -160,
              right: -120,
              child: _Glow(
                size: 460,
                color: AppColors.gold.withValues(alpha: 0.28),
              ),
            ),
            Positioned(
              bottom: -200,
              left: -140,
              child: _Glow(
                size: 520,
                color: AppColors.emeraldLight.withValues(alpha: 0.35),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: _buildCard(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 60,
            offset: const Offset(0, 28),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 118,
            height: 118,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppGradients.gold,
              boxShadow: [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.45),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            padding: const EdgeInsets.all(7),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              padding: const EdgeInsets.all(8),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/logo.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.mosque_rounded,
                    size: 54,
                    color: AppColors.emerald,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          GradientText(
            'مساجد المغرب',
            style: const TextStyle(
              fontFamily: 'Reem_Kufi',
              fontSize: 40,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
            gradient: const LinearGradient(
              colors: [AppColors.emeraldDark, AppColors.emeraldLight],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'MASSAJID DESKTOP',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 4,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _line(),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.gold,
                  shape: BoxShape.circle,
                ),
              ),
              _line(),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'منصة لإدارة وإحصاء مساجد المملكة المغربية\n'
            'ابدأ بالقاعدة الافتراضية أو اختر ملفًا آخر',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Reem_Kufi',
              fontSize: 15,
              height: 1.7,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _useDefaultDatabase,
              icon: const Icon(Icons.play_arrow_rounded, size: 24),
              label: const Text(
                'فتح القاعدة الافتراضية',
                style: TextStyle(
                  fontFamily: 'Reem_Kufi',
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.emerald,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                elevation: 0,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _pickDatabase,
              icon: const Icon(Icons.folder_open_rounded, size: 22),
              label: const Text(
                'اختيار قاعدة بيانات أخرى',
                style: TextStyle(
                  fontFamily: 'Reem_Kufi',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.emerald,
                side: const BorderSide(color: AppColors.emerald),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm + 2),
          const Text(
            'Base par défaut incluse, ou choisir un autre fichier SQLite',
            style: TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: const [
              _Feature(icon: Icons.storage_rounded, label: 'قاعدة محلية'),
              _Feature(icon: Icons.lock_outline_rounded, label: 'بيانات آمنة'),
              _Feature(icon: Icons.speed_rounded, label: 'أداء سريع'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _line() {
    return Container(
      width: 56,
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.gold.withValues(alpha: 0),
            AppColors.gold,
          ],
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Feature({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.gold),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Reem_Kufi',
            fontSize: 12.5,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  final double size;
  final Color color;

  const _Glow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}