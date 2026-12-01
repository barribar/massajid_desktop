import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Carte visuelle réutilisable pour les régions, provinces, préfectures et mosquées.
class EntityCard extends StatefulWidget {
  final String titleAr;
  final String titleFr;
  final String? subtitle;
  final String? badgeLabel;
  final IconData badgeIcon;
  final String? imageUrl;
  final String fallbackAsset;
  final VoidCallback? onTap;
  final GestureTapDownCallback? onSecondaryTapDown;
  final String actionHint;

  const EntityCard({
    super.key,
    required this.titleAr,
    required this.titleFr,
    this.subtitle,
    this.badgeLabel,
    this.badgeIcon = Icons.place_outlined,
    this.imageUrl,
    this.fallbackAsset = 'assets/images/placeholder.png',
    this.onTap,
    this.onSecondaryTapDown,
    this.actionHint = 'عرض',
  });

  @override
  State<EntityCard> createState() => _EntityCardState();
}

class _EntityCardState extends State<EntityCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final hasImage = widget.imageUrl != null && widget.imageUrl!.isNotEmpty;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.025 : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: _hovered ? AppColors.gold : AppColors.border,
              width: _hovered ? 1.4 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.emeraldDark.withValues(
                  alpha: _hovered ? 0.18 : 0.08,
                ),
                blurRadius: _hovered ? 30 : 16,
                offset: Offset(0, _hovered ? 14 : 7),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg - 1),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                onSecondaryTapDown: widget.onSecondaryTapDown,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _CardImage(
                            imageUrl: hasImage ? widget.imageUrl : null,
                            fallbackAsset: widget.fallbackAsset,
                            hovered: _hovered,
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: AppGradients.cardImageOverlay,
                            ),
                          ),
                          if (widget.badgeLabel != null)
                            Positioned(
                              top: AppSpacing.sm + 2,
                              left: AppSpacing.sm + 2,
                              child: _InfoBadge(
                                icon: widget.badgeIcon,
                                label: widget.badgeLabel!,
                              ),
                            ),
                          Positioned(
                            bottom: AppSpacing.sm + 2,
                            right: AppSpacing.sm + 2,
                            child: AnimatedOpacity(
                              opacity: _hovered ? 1 : 0.85,
                              duration: const Duration(milliseconds: 180),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      widget.actionHint,
                                      style: const TextStyle(
                                        fontFamily: 'Reem_Kufi',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.emeraldDark,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    const Icon(
                                      Icons.arrow_back_rounded,
                                      size: 14,
                                      color: AppColors.emeraldDark,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        12,
                        AppSpacing.md,
                        14,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.titleAr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Reem_Kufi',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.titleFr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.muted,
                            ),
                          ),
                          if (widget.subtitle != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.place_outlined,
                                  size: 12,
                                  color: AppColors.gold,
                                ),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    widget.subtitle!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontFamily: 'Reem_Kufi',
                                      fontSize: 11,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CardImage extends StatelessWidget {
  final String? imageUrl;
  final String fallbackAsset;
  final bool hovered;

  const _CardImage({
    required this.imageUrl,
    required this.fallbackAsset,
    required this.hovered,
  });

  @override
  Widget build(BuildContext context) {
    final image = imageUrl == null
        ? Image.asset(fallbackAsset, fit: BoxFit.cover)
        : Image.network(
            imageUrl!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                Image.asset(fallbackAsset, fit: BoxFit.cover),
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const _ImagePlaceholder();
            },
          );

    return AnimatedScale(
      scale: hovered ? 1.06 : 1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      child: image,
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.sandDark, AppColors.sand],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.mosque_outlined,
          size: 34,
          color: AppColors.emerald.withValues(alpha: 0.35),
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.emerald),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Reem_Kufi',
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.emeraldDark,
            ),
          ),
        ],
      ),
    );
  }
}
