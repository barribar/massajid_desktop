import 'package:flutter/material.dart';
import 'package:massajid_desktop/repositories/prefecture_repository.dart';
import 'package:massajid_desktop/utils/my_button.dart';
import '../models/prefecture_models.dart';
import '../widgets/dialog_icon.dart';

class DialogBoxAddPrefecture extends StatefulWidget {
  final VoidCallback? onPrefectureAdded;
  final int provinceId;

  const DialogBoxAddPrefecture({
    super.key,
    this.onPrefectureAdded,
    required this.provinceId,
  });

  @override
  State<DialogBoxAddPrefecture> createState() =>
      _DialogBoxAddPrefectureState();
}

class _DialogBoxAddPrefectureState extends State<DialogBoxAddPrefecture> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nomFrController = TextEditingController();
  final TextEditingController nomArController = TextEditingController();
  final TextEditingController wikipediaController = TextEditingController();
  final TextEditingController imageController = TextEditingController();

  @override
  void dispose() {
    nomFrController.dispose();
    nomArController.dispose();
    wikipediaController.dispose();
    imageController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final newPrefecture = Prefecture(
      nomFr: nomFrController.text,
      nomAr: nomArController.text,
      wikipediaUrl: wikipediaController.text,
      image: 'images/${imageController.text}',
      provinceIid: widget.provinceId,
    );
    await PrefectureRepository().insertPrefecture(newPrefecture);
    widget.onPrefectureAdded?.call();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تمت إضافة مقاطعة : ${nomFrController.text}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AlertDialog(
        title: Row(
          children: [
            const DialogIcon(icon: Icons.location_city_rounded),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'إضافة مقاطعة جديدة',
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
                    hintText: 'Arrondissement en français',
                    prefixIcon: Icon(Icons.public_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Entrer l'arrondissement";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: nomArController,
                  decoration: const InputDecoration(
                    hintText: 'اسم المقاطعة بالعربية',
                    prefixIcon: Icon(Icons.translate_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Entrer l'arrondissement";
                    }
                    return null;
                  },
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
