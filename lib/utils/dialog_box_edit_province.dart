import 'package:flutter/material.dart';

import '../models/province_models.dart';
import '../models/region_models.dart';
import '../repositories/province_repository.dart';
import '../repositories/region_repository.dart';
import '../widgets/dialog_icon.dart';

class DialogBoxEditProvince extends StatefulWidget {
  final Province province;
  final VoidCallback? onProvinceUpdated;

  const DialogBoxEditProvince({
    super.key,
    required this.province,
    this.onProvinceUpdated,
  });

  @override
  State<DialogBoxEditProvince> createState() => _DialogBoxEditProvinceState();
}

class _DialogBoxEditProvinceState extends State<DialogBoxEditProvince> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nomFrController;
  late TextEditingController nomArController;
  late TextEditingController imageController;
  late TextEditingController jihatController;
  late TextEditingController wikipediaUrlController;
  List<Region> regions = [];
  Region? selectedRegion;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    nomFrController = TextEditingController(text: widget.province.nomFr);
    nomArController = TextEditingController(text: widget.province.nomAr);
    imageController = TextEditingController(text: widget.province.image ?? '');
    jihatController = TextEditingController(text: widget.province.jihat);
    wikipediaUrlController =
        TextEditingController(text: widget.province.wikipediaUrl ?? '');
    _loadRegions();
  }

  @override
  void dispose() {
    nomFrController.dispose();
    nomArController.dispose();
    imageController.dispose();
    jihatController.dispose();
    wikipediaUrlController.dispose();
    super.dispose();
  }

  void _loadRegions() async {
    final repo = RegionRepository();
    final allRegions = await repo.getAllRegions();
    if (!mounted) return;
    setState(() {
      regions = allRegions;
      if (allRegions.isNotEmpty) {
        selectedRegion = allRegions.firstWhere(
          (r) => r.id == widget.province.regionId,
          orElse: () => allRegions.first,
        );
      }
      _loading = false;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final updatedProvince = Province(
      id: widget.province.id,
      nomFr: nomFrController.text,
      nomAr: nomArController.text,
      image: imageController.text,
      jihat: jihatController.text,
      wikipediaUrl: wikipediaUrlController.text,
      regionId: selectedRegion!.id!,
    );
    await ProvinceRepository().updateProvince(updatedProvince);
    widget.onProvinceUpdated?.call();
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
              'تعديل العمالة أو الإقليم',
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
                  controller: jihatController,
                  decoration: const InputDecoration(
                    labelText: 'Jihat',
                    prefixIcon: Icon(Icons.notes_rounded),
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
                DropdownButtonFormField<Region>(
                  initialValue: selectedRegion,
                  decoration: const InputDecoration(
                    labelText: 'الجهة',
                    prefixIcon: Icon(Icons.map_outlined),
                  ),
                  items: regions.map((region) {
                    return DropdownMenuItem(
                      value: region,
                      child: Text(
                        region.nomAr,
                        style: const TextStyle(fontFamily: 'Reem_Kufi'),
                      ),
                    );
                  }).toList(),
                  onChanged: (region) {
                    setState(() {
                      selectedRegion = region;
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
