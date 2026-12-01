import 'package:flutter/material.dart';
import 'package:massajid_desktop/utils/my_button.dart';

import '../models/region_models.dart';
import '../repositories/region_repository.dart';
import '../widgets/dialog_icon.dart';

class DialogBoxAddRegion extends StatefulWidget {
  final VoidCallback? onRegionAdded;

  const DialogBoxAddRegion({super.key, this.onRegionAdded});

  @override
  State<DialogBoxAddRegion> createState() => _DialogBoxAddRegionState();
}

class _DialogBoxAddRegionState extends State<DialogBoxAddRegion> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nomFrController = TextEditingController();
  final TextEditingController nomArController = TextEditingController();
  final TextEditingController commentaireController = TextEditingController();
  final TextEditingController wikipediaController = TextEditingController();
  final TextEditingController imageController = TextEditingController();

  RegionRepository? _repo;

  @override
  void dispose() {
    nomFrController.dispose();
    nomArController.dispose();
    commentaireController.dispose();
    wikipediaController.dispose();
    imageController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final newRegion = Region(
      nomFr: nomFrController.text,
      nomAr: nomArController.text,
      com: commentaireController.text,
      wikipediaUrl: wikipediaController.text,
      image: 'images/${imageController.text}',
    );
    _repo ??= RegionRepository();
    await _repo!.insertRegion(newRegion);
    widget.onRegionAdded?.call();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تمت إضافة جهة : ${nomFrController.text}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AlertDialog(
        title: Row(
          children: [
            DialogIcon(icon: Icons.map_rounded),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'إضافة جهة جديدة',
                textAlign: TextAlign.start,
                style: TextStyle(fontFamily: 'Reem_Kufi'),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nomFrController,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    hintText: 'Region en français',
                    prefixIcon: Icon(Icons.public_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Entrer la region';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: nomArController,
                  decoration: const InputDecoration(
                    hintText: 'اسم الجهة بالعربية',
                    prefixIcon: Icon(Icons.translate_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Entrer la region';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: commentaireController,
                  decoration: const InputDecoration(
                    hintText: 'Commentaire',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: wikipediaController,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    hintText: 'URL Wikipedia',
                    prefixIcon: Icon(Icons.link_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: imageController,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    hintText: 'Nom de l’image',
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: MyButton(
                        text: 'حفظ',
                        icon: Icons.check_rounded,
                        onPressed: _save,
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
