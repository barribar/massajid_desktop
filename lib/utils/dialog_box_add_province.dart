import 'package:flutter/material.dart';
import 'package:massajid_desktop/repositories/province_repository.dart';
import 'package:massajid_desktop/utils/my_button.dart';
import '../models/province_models.dart';
import '../widgets/dialog_icon.dart';

class DialogBoxAddProvince extends StatefulWidget {
  final VoidCallback? onProvinceAdded;
  final int regionId;

  const DialogBoxAddProvince({
    super.key,
    this.onProvinceAdded,
    required this.regionId,
  });

  @override
  State<DialogBoxAddProvince> createState() => _DialogBoxAddProvinceState();
}

class _DialogBoxAddProvinceState extends State<DialogBoxAddProvince> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nomFrController = TextEditingController();
  final TextEditingController nomArController = TextEditingController();
  final TextEditingController jihatController = TextEditingController();
  final TextEditingController wikipediaController = TextEditingController();
  final TextEditingController imageController = TextEditingController();

  @override
  void dispose() {
    nomFrController.dispose();
    nomArController.dispose();
    jihatController.dispose();
    wikipediaController.dispose();
    imageController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final newProvince = Province(
      nomFr: nomFrController.text,
      nomAr: nomArController.text,
      jihat: jihatController.text,
      wikipediaUrl: wikipediaController.text,
      image: 'images/${imageController.text}',
      regionId: widget.regionId,
    );
    await ProvinceRepository().insertProvince(newProvince);
    widget.onProvinceAdded?.call();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تمت إضافة عمالة : ${nomFrController.text}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AlertDialog(
        title: Row(
          children: [
            const DialogIcon(icon: Icons.account_balance_rounded),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'إضافة عمالة أو إقليم',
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
                    hintText: 'Province en français',
                    prefixIcon: Icon(Icons.public_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Entrer la province';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: nomArController,
                  decoration: const InputDecoration(
                    hintText: 'اسم العمالة أو الإقليم بالعربية',
                    prefixIcon: Icon(Icons.translate_rounded),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Entrer la province';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: jihatController,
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
