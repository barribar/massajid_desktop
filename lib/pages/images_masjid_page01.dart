import 'package:flutter/material.dart';
import 'package:massajid_desktop/models/image_masjid_models.dart';
import 'package:massajid_desktop/utils/image_preview_page.dart';
import '../models/masjid_models.dart';
import '../repositories/image_masjid_repository.dart';

import 'package:url_launcher/url_launcher.dart';

import '../utils/dialog_box_add_image.dart';

import 'package:file_picker/file_picker.dart';

import '../theme/app_theme.dart';
import '../widgets/state_views.dart';

class ImagesMasjidPage extends StatefulWidget {
  final void Function(ImageMasjid)? onImageMasjidSelected;

  final Masjid masjid;

  final VoidCallback? onBack;

  const ImagesMasjidPage({
    super.key,
    required this.masjid,
    this.onBack,
    this.onImageMasjidSelected,
  });

  @override
  State<ImagesMasjidPage> createState() => _ImagesMasjidPageState();
}

class _ImagesMasjidPageState extends State<ImagesMasjidPage> {
  final ImageMasjidRepository _repository = ImageMasjidRepository();
  late Future<List<String>> _imagesMasjidFuture;

  @override
  void initState() {
    super.initState();
    _imagesMasjidFuture = _repository.getImagesMasjidByMasjid(
      widget.masjid.id!,
      widget.masjid.imageDir,
    );
  }

  Future<void> _addImages() async {
    String? selectedDirectory = await FilePicker.platform.getDirectoryPath();
    if (selectedDirectory == null) return;
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) => DialogBoxAddImage(
        masjid: widget.masjid,
        selectedDirectory: selectedDirectory,
        onImagesImported: () {
          setState(() {
            _imagesMasjidFuture = _repository.getImagesMasjidByMasjid(
              widget.masjid.id!,
              widget.masjid.imageDir,
            );
          });
        },
      ),
    );
  }

  String get _heroImageUrl {
    final path = widget.masjid.imageDir.replaceAll('\\', '/');
    if (path.isEmpty) return '';
    return 'https://github.com/barribar/massajid_images/blob/main/images/${path}01.jpg?raw=true';
  }

  @override
  Widget build(BuildContext context) {
    final masjid = widget.masjid;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHero(masjid),
            const SizedBox(height: AppSpacing.md),
            _buildInfoCard(masjid),
            const SizedBox(height: AppSpacing.lg),
            _buildGalleryHeader(),
            const SizedBox(height: AppSpacing.md),
            _buildGallery(),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(Masjid masjid) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: SizedBox(
        height: 300,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _heroImageUrl.isEmpty
                ? Image.asset(
                    'assets/images/placeholder.png',
                    fit: BoxFit.cover,
                  )
                : Image.network(
                    _heroImageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        Image.asset(
                      'assets/images/placeholder.png',
                      fit: BoxFit.cover,
                    ),
                  ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x33000000), Color(0xE6083A2F)],
                  stops: [0.2, 1.0],
                ),
              ),
            ),
            Positioned(
              top: AppSpacing.md,
              right: AppSpacing.md,
              child: _GlassButton(
                icon: Icons.arrow_forward_rounded,
                label: 'الرجوع إلى المساجد',
                onPressed: widget.onBack,
              ),
            ),
            Positioned(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.lg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    masjid.nomAr,
                    style: const TextStyle(
                  fontFamily: 'Reem_Kufi',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    masjid.nomFr,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      if ((masjid.quartier ?? '').isNotEmpty)
                        _HeroChip(
                          icon: Icons.holiday_village_outlined,
                          label: masjid.quartier!,
                        ),
                      if ((masjid.adresse ?? '').isNotEmpty)
                        _HeroChip(
                          icon: Icons.place_outlined,
                          label: masjid.adresse!,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(Masjid masjid) {
    final rows = <Widget>[
      _InfoTile(
        icon: Icons.holiday_village_outlined,
        label: 'الحي',
        value: masjid.quartier,
      ),
      _InfoTile(
        icon: Icons.place_outlined,
        label: 'العنوان',
        value: masjid.adresse,
      ),
      _InfoTile(
        icon: Icons.notes_rounded,
        label: 'تعليق',
        value: masjid.commentaire,
      ),
      _InfoTile(
        icon: Icons.facebook_rounded,
        label: 'Facebook',
        value: masjid.facebookUrl,
        onTap: (value) => _openLink(value),
      ),
      _InfoTile(
        icon: Icons.map_outlined,
        label: 'الموقع',
        value: masjid.position,
        onTap: (value) => _openLink(value, isMap: true),
      ),
      _InfoTile(
        icon: Icons.code_rounded,
        label: 'Iframe',
        value: masjid.iframe,
        onTap: (value) => _openLink(value),
      ),
    ];

    final hasInfo = [
      masjid.quartier,
      masjid.adresse,
      masjid.commentaire,
      masjid.facebookUrl,
      masjid.position,
      masjid.iframe,
    ].any((value) => value != null && value.isNotEmpty);

    if (!hasInfo) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(
                Icons.info_outline_rounded,
                size: 20,
                color: AppColors.emerald,
              ),
              SizedBox(width: 8),
              Text(
                'معلومات المسجد',
                style: TextStyle(
                  fontFamily: 'Reem_Kufi',
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ...rows,
        ],
      ),
    );
  }

  Widget _buildGalleryHeader() {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            gradient: AppGradients.gold,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.photo_library_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'معرض الصور',
              style: TextStyle(
                fontFamily: 'Reem_Kufi',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            Text(
              'Galerie d’images',
              style: TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
          ],
        ),
        const Spacer(),
        FilledButton.icon(
          onPressed: _addImages,
          icon: const Icon(Icons.add_photo_alternate_outlined, size: 20),
          label: const Text(
            'إضافة صور',
            style: TextStyle(fontFamily: 'Reem_Kufi'),
          ),
        ),
      ],
    );
  }

  Widget _buildGallery() {
    return FutureBuilder<List<String>>(
      future: _imagesMasjidFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: LoadingView(),
          );
        }
        if (snapshot.hasError) {
          return ErrorView(error: snapshot.error);
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return EmptyState(
            title: 'لا توجد صور لهذا المسجد',
            subtitle: 'أضف صوراً من مجلد على جهازك لعرضها هنا.',
            icon: Icons.photo_library_outlined,
            action: FilledButton.icon(
              onPressed: _addImages,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text(
                'إضافة صور',
                style: TextStyle(fontFamily: 'Reem_Kufi'),
              ),
            ),
          );
        }

        final images = snapshot.data!;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: images.length,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            mainAxisExtent: 150,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemBuilder: (context, index) {
            final imageUrl = images[index];
            return _GalleryTile(
              imageUrl: imageUrl,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ImagePreviewPage(imageUrl: imageUrl),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _openLink(String value, {bool isMap = false}) async {
    try {
      Uri uri;
      if (isMap) {
        final encoded = Uri.encodeComponent(value);
        uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$encoded');
      } else {
        uri = Uri.parse(value);
      }

      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Impossible d'ouvrir ce lien")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lien invalide')),
        );
      }
    }
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final ValueChanged<String>? onTap;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final data = value;
    if (data == null || data.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.emerald.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: AppColors.emerald),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                fontFamily: 'Reem_Kufi',
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
          Expanded(
            child: onTap != null
                ? InkWell(
                    onTap: () => onTap!(data),
                    child: Text(
                      data,
                      style: const TextStyle(
                        color: AppColors.info,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  )
                : Text(data),
          ),
        ],
      ),
    );
  }
}

class _HeroChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _HeroChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.goldLight),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Reem_Kufi',
              fontSize: 12.5,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const _GlassButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    if (onPressed == null) return const SizedBox.shrink();
    return Material(
      color: Colors.white.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: Colors.black),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Reem_Kufi',
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GalleryTile extends StatefulWidget {
  final String imageUrl;
  final VoidCallback onTap;

  const _GalleryTile({required this.imageUrl, required this.onTap});

  @override
  State<_GalleryTile> createState() => _GalleryTileState();
}

class _GalleryTileState extends State<_GalleryTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: _hovered ? AppColors.gold : AppColors.border,
              width: _hovered ? 1.6 : 1,
            ),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: AppColors.emeraldDark.withValues(alpha: 0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md - 1),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedScale(
                  scale: _hovered ? 1.08 : 1,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  child: Image.network(
                    widget.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Image.asset(
                      'assets/images/placeholder.png',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                AnimatedOpacity(
                  opacity: _hovered ? 1 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: const DecoratedBox(
                    decoration: BoxDecoration(color: Color(0x33000000)),
                    child: Center(
                      child: Icon(
                        Icons.zoom_in_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
