import 'package:flutter/material.dart';
import 'package:massajid_desktop/repositories/masjid_repository.dart';
import 'package:massajid_desktop/repositories/prefecture_repository.dart';
import '../models/masjid_models.dart';
import '../models/prefecture_models.dart';
import '../widgets/dialog_icon.dart';

class DialogBoxEditMasjid extends StatefulWidget {
  final Masjid masjid;
  final VoidCallback? onMasjidUpdated;

  const DialogBoxEditMasjid({
    super.key,
    required this.masjid,
    this.onMasjidUpdated,
  });

  @override
  State<DialogBoxEditMasjid> createState() => _DialogBoxEditMasjidState();
}

class _DialogBoxEditMasjidState extends State<DialogBoxEditMasjid> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nomFrController;
  late TextEditingController nomArController;
  late TextEditingController imageDirController;
  late TextEditingController quartierController;
  late TextEditingController adresseController;
  late TextEditingController commentaireController;
  late TextEditingController facebookUrlController;
  late TextEditingController positionController;
  late TextEditingController iframeController;

  List<Prefecture> prefectures = [];
  Prefecture? selectedPrefecture;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    nomFrController = TextEditingController(text: widget.masjid.nomFr);
    nomArController = TextEditingController(text: widget.masjid.nomAr);
    imageDirController = TextEditingController(text: widget.masjid.imageDir);
    quartierController =
        TextEditingController(text: widget.masjid.quartier ?? '');
    adresseController = TextEditingController(text: widget.masjid.adresse);
    commentaireController =
        TextEditingController(text: widget.masjid.commentaire);
    facebookUrlController =
        TextEditingController(text: widget.masjid.facebookUrl);
    positionController = TextEditingController(text: widget.masjid.position);
    iframeController = TextEditingController(text: widget.masjid.iframe);

    _loadPrefectures();
  }

  @override
  void dispose() {
    nomFrController.dispose();
    nomArController.dispose();
    imageDirController.dispose();
    quartierController.dispose();
    adresseController.dispose();
    commentaireController.dispose();
    facebookUrlController.dispose();
    positionController.dispose();
    iframeController.dispose();
    super.dispose();
  }

  void _loadPrefectures() async {
    final repo = PrefectureRepository();
    final allPrefectures = await repo.getAllPrefectures();
    if (!mounted) return;
    setState(() {
      prefectures = allPrefectures;
      if (allPrefectures.isNotEmpty) {
        selectedPrefecture = allPrefectures.firstWhere(
          (r) => r.id == widget.masjid.prefectureId,
          orElse: () => allPrefectures.first,
        );
      }
      _loading = false;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final updatedMasjid = Masjid(
      id: widget.masjid.id,
      nomFr: nomFrController.text,
      nomAr: nomArController.text,
      quartier: quartierController.text,
      adresse: adresseController.text,
      commentaire: commentaireController.text,
      facebookUrl: facebookUrlController.text,
      position: positionController.text,
      iframe: iframeController.text,
      imageDir: imageDirController.text,
      prefectureId: selectedPrefecture!.id!,
    );
    await MasjidRepository().updateMasjid(updatedMasjid);
    widget.onMasjidUpdated?.call();
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const AlertDialog(
        content: SizedBox(
          height: 100,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return AlertDialog(
      title: Row(
        children: [
          const DialogIcon(icon: Icons.edit_outlined),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'تعديل المسجد',
              textAlign: TextAlign.start,
              style: TextStyle(fontFamily: 'Reem_Kufi'),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 540,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: nomArController,
                        decoration: const InputDecoration(
                          labelText: 'الاسم بالعربية',
                          prefixIcon: Icon(Icons.translate_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: nomFrController,
                        textDirection: TextDirection.ltr,
                        decoration: const InputDecoration(
                          labelText: 'Nom en français',
                          prefixIcon: Icon(Icons.public_rounded),
                        ),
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
                          labelText: 'الحي / Quartier',
                          prefixIcon: Icon(Icons.holiday_village_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: adresseController,
                        decoration: const InputDecoration(
                          labelText: 'العنوان / Adresse',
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
                    labelText: 'Commentaire',
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: facebookUrlController,
                        textDirection: TextDirection.ltr,
                        decoration: const InputDecoration(
                          labelText: 'Facebook',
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
                          labelText: 'Position',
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
                    labelText: 'Iframe',
                    prefixIcon: Icon(Icons.code_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: imageDirController,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    labelText: 'Dossier des images',
                    prefixIcon: Icon(Icons.folder_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<Prefecture>(
                  initialValue: selectedPrefecture,
                  decoration: const InputDecoration(
                    labelText: 'المقاطعة',
                    prefixIcon: Icon(Icons.location_city_outlined),
                  ),
                  items: prefectures.map((prefecture) {
                    return DropdownMenuItem(
                      value: prefecture,
                      child: Text(
                        prefecture.nomAr,
                        style: const TextStyle(fontFamily: 'Reem_Kufi'),
                      ),
                    );
                  }).toList(),
                  onChanged: (prefecture) {
                    setState(() {
                      selectedPrefecture = prefecture;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء', style: TextStyle(fontFamily: 'Reem_Kufi')),
        ),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.check_rounded, size: 18),
          label: const Text('حفظ', style: TextStyle(fontFamily: 'Reem_Kufi')),
        ),
      ],
    );
  }
}
