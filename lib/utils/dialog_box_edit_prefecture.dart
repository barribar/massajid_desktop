import 'package:flutter/material.dart';

import '../models/prefecture_models.dart';
import '../models/province_models.dart';
import '../repositories/prefecture_repository.dart';
import '../repositories/province_repository.dart';
import '../widgets/dialog_icon.dart';

class DialogBoxEditPrefecture extends StatefulWidget {
  final Prefecture prefecture;
  final VoidCallback? onPrefectureUpdated;

  const DialogBoxEditPrefecture({
    super.key,
    required this.prefecture,
    this.onPrefectureUpdated,
  });

  @override
  State<DialogBoxEditPrefecture> createState() =>
      _DialogBoxEditPrefectureState();
}

class _DialogBoxEditPrefectureState extends State<DialogBoxEditPrefecture> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nomFrController;
  late TextEditingController nomArController;
  late TextEditingController imageController;
  late TextEditingController wikipediaUrlController;
  List<Province> provinces = [];
  Province? selectedProvince;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    nomFrController = TextEditingController(text: widget.prefecture.nomFr);
    nomArController = TextEditingController(text: widget.prefecture.nomAr);
    imageController =
        TextEditingController(text: widget.prefecture.image ?? '');
    wikipediaUrlController =
        TextEditingController(text: widget.prefecture.wikipediaUrl ?? '');
    _loadProvinces();
  }

  @override
  void dispose() {
    nomFrController.dispose();
    nomArController.dispose();
    imageController.dispose();
    wikipediaUrlController.dispose();
    super.dispose();
  }

  void _loadProvinces() async {
    final repo = ProvinceRepository();
    final allProvinces = await repo.getAllProvinces();
    if (!mounted) return;
    setState(() {
      provinces = allProvinces;
      if (allProvinces.isNotEmpty) {
        selectedProvince = allProvinces.firstWhere(
          (r) => r.id == widget.prefecture.provinceIid,
          orElse: () => allProvinces.first,
        );
      }
      _loading = false;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final updatedPrefecture = Prefecture(
      id: widget.prefecture.id,
      nomFr: nomFrController.text,
      nomAr: nomArController.text,
      image: imageController.text,
      wikipediaUrl: wikipediaUrlController.text,
      provinceIid: selectedProvince!.id!,
    );
    await PrefectureRepository().updatePrefecture(updatedPrefecture);
    widget.onPrefectureUpdated?.call();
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
              'تعديل المقاطعة',
              textAlign: TextAlign.start,
              style: TextStyle(fontFamily: 'Reem_Kufi'),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nomArController,
                  decoration: const InputDecoration(
                    labelText: 'الاسم بالعربية',
                    prefixIcon: Icon(Icons.translate_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: nomFrController,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    labelText: 'Nom en français',
                    prefixIcon: Icon(Icons.public_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: imageController,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    labelText: 'Nom de l’image',
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: wikipediaUrlController,
                  textDirection: TextDirection.ltr,
                  decoration: const InputDecoration(
                    labelText: 'URL Wikipedia',
                    prefixIcon: Icon(Icons.link_rounded),
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<Province>(
                  initialValue: selectedProvince,
                  decoration: const InputDecoration(
                    labelText: 'العمالة أو الإقليم',
                    prefixIcon: Icon(Icons.account_balance_outlined),
                  ),
                  items: provinces.map((province) {
                    return DropdownMenuItem(
                      value: province,
                      child: Text(
                        province.nomAr,
                        style: const TextStyle(fontFamily: 'Reem_Kufi'),
                      ),
                    );
                  }).toList(),
                  onChanged: (province) {
                    setState(() {
                      selectedProvince = province;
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
