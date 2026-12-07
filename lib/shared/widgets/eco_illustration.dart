import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum IllustrationKind { recycle, success, rewards, collection }

/// Recycling illustration composed in code (no image assets needed):
/// a soft green blob, a yellow sun, a central badge and floating leaves.
class EcoIllustration extends StatelessWidget {
  final double size;
  final IllustrationKind kind;

  const EcoIllustration({
    super.key,
    this.size = 260,
    this.kind = IllustrationKind.recycle,
  });

  IconData get _centerIcon => switch (kind) {
        IllustrationKind.recycle => Icons.recycling_rounded,
        IllustrationKind.success => Icons.check_rounded,
        IllustrationKind.rewards => Icons.card_giftcard_rounded,
        IllustrationKind.collection => Icons.local_shipping_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final s = size;
    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: CustomPaint(painter: _BlobPainter())),
          // Sun
          Positioned(
            right: s * 0.06,
            top: s * 0.04,
            child: Container(
              width: s * 0.22,
              height: s * 0.22,
              decoration: const BoxDecoration(
                color: AppColors.warmYellow,
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Ground line
          Positioned(
            left: s * 0.12,
            right: s * 0.12,
            bottom: s * 0.13,
            child: Container(
              height: s * 0.035,
              decoration: BoxDecoration(
                color: AppColors.darkGreen.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
          ),
          // Central badge
          Align(
            alignment: const Alignment(0, 0.05),
            child: Container(
              width: s * 0.46,
              height: s * 0.46,
              decoration: BoxDecoration(
                color: AppColors.darkGreen,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: s * 0.025),
              ),
              child: Icon(_centerIcon,
                  color: AppColors.primaryGreen, size: s * 0.24),
            ),
          ),
          _leaf(s * 0.08, s * 0.20, -0.6, s * 0.15, AppColors.darkGreen),
          _leaf(s * 0.74, s * 0.58, 0.7, s * 0.13, AppColors.darkGreen),
          _leaf(s * 0.16, s * 0.64, 0.3, s * 0.11, AppColors.primaryGreen),
          _dot(s * 0.70, s * 0.30, s * 0.05, AppColors.white),
          _dot(s * 0.24, s * 0.42, s * 0.035, AppColors.warmYellow),
          _dot(s * 0.62, s * 0.80, s * 0.03, AppColors.darkGreen),
        ],
      ),
    );
  }

  Widget _leaf(double left, double top, double angle, double size, Color c) =>
      Positioned(
        left: left,
        top: top,
        child: Transform.rotate(
          angle: angle,
          child: Icon(Icons.eco_rounded, size: size, color: c),
        ),
      );

  Widget _dot(double left, double top, double size, Color c) => Positioned(
        left: left,
        top: top,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
      );
}

class _BlobPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.52);
    final r = size.width * 0.42;
    final path = Path();
    const n = 120;
    for (var i = 0; i <= n; i++) {
      final t = i / n * 2 * pi;
      final wobble = 1 + 0.06 * sin(3 * t) + 0.04 * cos(5 * t + 1);
      final p = c + Offset(cos(t), sin(t)) * r * wobble;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, Paint()..color = AppColors.softGreen);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
