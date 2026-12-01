import 'package:flutter/material.dart';
import '../models/region_models.dart';
import '../repositories/region_repository.dart';
import '../widgets/dialog_icon.dart';

class DialogBoxEditRegion extends StatefulWidget {
  final Region region;
  final VoidCallback? onRegionUpdated;

  const DialogBoxEditRegion({
    super.key,
    required this.region,
    this.onRegionUpdated,
  });

  @override
  State<DialogBoxEditRegion> createState() => _DialogBoxEditRegionState();
}

class _DialogBoxEditRegionState extends State<DialogBoxEditRegion> {
  final _formKey = GlobalKey<FormState>();
  RegionRepository? _repo;

  late TextEditingController nomFrController;
  late TextEditingController nomArController;
  late TextEditingController imageController;
  late TextEditingController comController;
  late TextEditingController wikipediaUrlController;

  @override
  void initState() {
    super.initState();
    nomFrController = TextEditingController(text: widget.region.nomFr);
    nomArController = TextEditingController(text: widget.region.nomAr);
    imageController = TextEditingController(text: widget.region.image ?? '');
    comController = TextEditingController(text: widget.region.com ?? '');
    wikipediaUrlController =
        TextEditingController(text: widget.region.wikipediaUrl ?? '');
  }

  @override
  void dispose() {
    nomFrController.dispose();
    nomArController.dispose();
    imageController.dispose();
    comController.dispose();
    wikipediaUrlController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final updatedRegion = Region(
      id: widget.region.id,
      nomFr: nomFrController.text,
      nomAr: nomArController.text,
      image: imageController.text,
      com: comController.text,
      wikipediaUrl: wikipediaUrlController.text,
    );
    _repo ??= RegionRepository();
    await _repo!.updateRegion(updatedRegion);
    widget.onRegionUpdated?.call();
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          const DialogIcon(icon: Icons.edit_outlined),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'تعديل الجهة',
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
                  controller: comController,
                  decoration: const InputDecoration(
                    labelText: 'Commentaire',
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
