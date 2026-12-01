import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Motif géométrique discret réutilisable (losanges marocains).
class MoroccanPattern extends StatelessWidget {
  final Color color;
  final double step;

  const MoroccanPattern({
    super.key,
    this.color = const Color(0x0A0E5C4A),
    this.step = 64,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(painter: _MoroccanPatternPainter(color, step)),
    );
  }
}

/// Fond décoratif avec dégradé sable et motif géométrique discret.
class AppBackground extends StatelessWidget {
  final Widget child;
  final bool showPattern;

  const AppBackground({
    super.key,
    required this.child,
    this.showPattern = true,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppGradients.background),
      child: Stack(
        children: [
          if (showPattern)
            const Positioned.fill(child: MoroccanPattern()),
          Positioned(
            top: -140,
            left: -100,
            child: _GlowBlob(
              size: 340,
              color: AppColors.gold.withValues(alpha: 0.10),
            ),
          ),
          Positioned(
            bottom: -180,
            right: -120,
            child: _GlowBlob(
              size: 420,
              color: AppColors.emerald.withValues(alpha: 0.08),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _GlowBlob extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowBlob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

class _MoroccanPatternPainter extends CustomPainter {
  final Color color;
  final double step;

  _MoroccanPatternPainter(this.color, this.step);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final radius = step * 0.23;

    for (double y = -step; y < size.height + step; y += step) {
      for (double x = -step; x < size.width + step; x += step) {
        final path = Path()
          ..moveTo(x, y - radius)
          ..lineTo(x + radius, y)
          ..lineTo(x, y + radius)
          ..lineTo(x - radius, y)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MoroccanPatternPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.step != step;
}
