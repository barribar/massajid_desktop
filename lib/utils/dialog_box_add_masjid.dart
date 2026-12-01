import 'package:flutter/material.dart';
import 'package:massajid_desktop/repositories/masjid_repository.dart';
import 'package:massajid_desktop/utils/my_button.dart';
import '../models/masjid_models.dart';
import '../widgets/dialog_icon.dart';

class DialogBoxAddMasjid extends StatefulWidget {
  final VoidCallback? onMasjidAdded;
  final int prefectureId;

  const DialogBoxAddMasjid({
    super.key,
    this.onMasjidAdded,
    required this.prefectureId,
  });

  @override
  State<DialogBoxAddMasjid> createState() => _DialogBoxAddMasjidState();
}

class _DialogBoxAddMasjidState extends State<DialogBoxAddMasjid> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nomFrController = TextEditingController();
  final TextEditingController nomArController = TextEditingController();
  final TextEditingController facebookController = TextEditingController();
  final TextEditingController imageDirController = TextEditingController();
  final TextEditingController quartierController = TextEditingController();
  final TextEditingController adresseController = TextEditingController();
  final TextEditingController commentaireController = TextEditingController();
  final TextEditingController positionController = TextEditingController();
  final TextEditingController iframeController = TextEditingController();

  @override
  void dispose() {
    nomFrController.dispose();
    nomArController.dispose();
    facebookController.dispose();
    imageDirController.dispose();
    quartierController.dispose();
    adresseController.dispose();
    commentaireController.dispose();
    positionController.dispose();
    iframeController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final newMasjid = Masjid(
      nomFr: nomFrController.text,
      nomAr: nomArController.text,
      quartier: quartierController.text,
      adresse: adresseController.text,
      commentaire: commentaireController.text,
      facebookUrl: facebookController.text,
      position: positionController.text,
      iframe: iframeController.text,
      imageDir: imageDirController.text,
      prefectureId: widget.prefectureId,
    );
    await MasjidRepository().insertMasjid(newMasjid);
    widget.onMasjidAdded?.call();
    if (!mounted) return;
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تمت إضافة مسجد : ${nomFrController.text}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: AlertDialog(
        title: Row(
          children: [
            const DialogIcon(icon: Icons.mosque_rounded),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'إضافة مسجد جديد',
                textAlign: TextAlign.start,
                style: TextStyle(fontFamily: 'Reem_Kufi'),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: nomArController,
                        decoration: const InputDecoration(
                          hintText: 'اسم المسجد بالعربية',
                          prefixIcon: Icon(Icons.translate_rounded),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Entrer Masjid';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: nomFrController,
                        textDirection: TextDirection.ltr,
                        decoration: const InputDecoration(
                          hintText: 'Masjid en français',
                          prefixIcon: Icon(Icons.public_rounded),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Entrer Masjid';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: quartierController,
                        decoration: const InputDecoration(
                          hintText: 'الحي / Quartier',
                          prefixIcon: Icon(Icons.holiday_village_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: adresseController,
                        decoration: const InputDecoration(
                          hintText: 'العنوان / Adresse',
                          prefixIcon: Icon(Icons.place_outlined),
                        ),
                      ),
                    ),
                  ],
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
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: facebookController,
                        textDirection: TextDirection.ltr,
                        decoration: const InputDecoration(
                          hintText: 'Facebook',
                          prefixIcon: Icon(Icons.facebook_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: positionController,
                        textDirection: TextDirection.ltr,
                        decoration: const InputDecoration(
                          hintText: 'Position',
                          prefixIcon: Icon(Icons.map_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: iframeController,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    hintText: 'Iframe',
                    prefixIcon: Icon(Icons.code_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: imageDirController,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    hintText: 'Dossier des images',
                    prefixIcon: Icon(Icons.folder_outlined),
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
