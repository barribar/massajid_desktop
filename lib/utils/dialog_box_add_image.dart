import 'dart:io';
import 'package:flutter/material.dart';
import 'package:massajid_desktop/models/masjid_models.dart';
import 'package:massajid_desktop/repositories/image_masjid_repository.dart';
import 'package:massajid_desktop/utils/my_button.dart';

import '../models/image_masjid_models.dart';
import '../widgets/dialog_icon.dart';

class DialogBoxAddImage extends StatefulWidget {
  final Masjid masjid;
  final VoidCallback? onImagesImported;
  final String selectedDirectory;

  const DialogBoxAddImage({
    super.key,
    required this.masjid,
    required this.selectedDirectory,
    this.onImagesImported,
  });

  @override
  State<DialogBoxAddImage> createState() => _DialogBoxAddImageState();
}

class _DialogBoxAddImageState extends State<DialogBoxAddImage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController imageDirController = TextEditingController();

  @override
  void initState() {
    super.initState();
    imageDirController.text = widget.selectedDirectory.isNotEmpty
        ? widget.selectedDirectory
        : widget.masjid.imageDir;
  }

  @override
  void dispose() {
    imageDirController.dispose();
    super.dispose();
  }

  Future<void> _importImages() async {
    final relativePath = imageDirController.text.trim().replaceAll('\\', '/');

    final fullPath = relativePath.startsWith('/')
        ? relativePath
        : '/mnt/65833C942462E4CD/Photo/static/$relativePath';

    final directory = Directory(fullPath);

    if (!directory.existsSync()) {
      await _showAlert('المجلد غير موجود', fullPath);
      return;
    }

    final imageFiles = directory
        .listSync()
        .whereType<File>()
        .where((file) {
          final path = file.path.toLowerCase();
          return path.endsWith('.jpg') ||
              path.endsWith('.jpeg') ||
              path.endsWith('.png');
        })
        .toList();

    final repo = ImageMasjidRepository();

    int inserted = 0;
    int skipped = 0;

    for (final file in imageFiles) {
      final filename = file.uri.pathSegments.last.split('.').first;

      if (filename == '01') {
        skipped++;
        continue;
      }
      final imageMasjid = ImageMasjid(
        masjidId: widget.masjid.id!,
        njpg: filename,
      );
      try {
        final id = await repo.insertImageMasjid(imageMasjid);
        if (id > 0) {
          inserted++;
        } else {
          skipped++;
        }
      } catch (e) {
        skipped++;
      }
    }

    await _showAlert(
      'استيراد الصور',
      'تم إدخال: $inserted\nتم تجاهل: $skipped',
    );
    widget.onImagesImported?.call();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _showAlert(String title, String message) async {
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          title,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontFamily: 'Reem_Kufi'),
        ),
        content: Text(
          message,
          textDirection: TextDirection.rtl,
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('حسناً', textDirection: TextDirection.rtl),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AlertDialog(
        title: Row(
          children: [
            const DialogIcon(icon: Icons.add_photo_alternate_rounded),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'إضافة صور للمسجد',
                textAlign: TextAlign.start,
                style: TextStyle(fontFamily: 'Reem_Kufi'),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'المسجد: ${widget.masjid.nomAr}',
                  style: const TextStyle(
                    fontFamily: 'Reem_Kufi',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  readOnly: true,
                  textDirection: TextDirection.ltr,
                  controller: imageDirController,
                  decoration: const InputDecoration(
                    hintText: 'مسار مجلد الصور',
                    prefixIcon: Icon(Icons.folder_open_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'أدخل مسار الصور';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: MyButton(
                        text: 'استيراد الصور',
                        icon: Icons.download_rounded,
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            _importImages();
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MyButton(
                        text: 'إلغاء',
                        secondary: true,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
