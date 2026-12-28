import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Editorial brown-and-white vector background illustration for the Stocka
/// splash screen: warm ivory linen canvas, curved espresso & sandalwood wave
/// layers, subtle architectural shelf & crate silhouettes, delicate dot grid,
/// and a gentle ambient drift driven by [progress].
class SplashBackgroundPainter extends CustomPainter {
  SplashBackgroundPainter({required this.progress});

  /// Continuous looping animation value in `[0.0, 1.0)`.
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double wave = math.sin(progress * 2 * math.pi);
    final double waveCos = math.cos(progress * 2 * math.pi);

    // 1. Warm ivory-white gradient base
    final Rect fullRect = Offset.zero & size;
    canvas.drawRect(
      fullRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFFFFCF8),
            Color(0xFFF9F3EA),
            Color(0xFFF2E6D7),
          ],
          stops: <double>[0.0, 0.58, 1.0],
        ).createShader(fullRect),
    );

    // 2. Soft top-right warm sandal halo
    canvas.drawCircle(
      Offset(w * 0.88, h * 0.10 + wave * 6),
      math.max(w, h) * 0.36,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            AppColors.sandal.withValues(alpha: 0.24),
            AppColors.sandal.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(
            center: Offset(w * 0.88, h * 0.10 + wave * 6),
            radius: math.max(w, h) * 0.36,
          ),
        ),
    );

    // 3. Soft top-left espresso organic arch
    final Path topLeftArch = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.62, 0)
      ..quadraticBezierTo(
        w * 0.34,
        h * 0.11 + waveCos * 5,
        0,
        h * 0.22 + wave * 4,
      )
      ..close();
    canvas.drawPath(
      topLeftArch,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            AppColors.primaryLight.withValues(alpha: 0.13),
            AppColors.sandal.withValues(alpha: 0.06),
          ],
        ).createShader(Rect.fromLTWH(0, 0, w * 0.62, h * 0.25)),
    );

    // 4. Delicate architectural dot grid across the upper canvas
    final Paint dotPaint = Paint()
      ..color = AppColors.bronze.withValues(alpha: 0.09);
    const double step = 30;
    for (double y = 36; y < h * 0.68; y += step) {
      for (double x = 24; x < w; x += step) {
        final double distFromCenter =
            ((Offset(x, y) - Offset(w * 0.5, h * 0.42)).distance) /
                (math.max(w, h) * 0.55);
        if (distFromCenter < 0.34) continue;
        canvas.drawCircle(Offset(x, y), 1.35, dotPaint);
      }
    }

    // 5. Concentric subtle rings framing the center logo emblem
    final Offset emblemCenter = Offset(w * 0.5, h * 0.41);
    final Paint ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawCircle(
      emblemCenter,
      math.min(w, h) * (0.28 + wave * 0.008),
      ringPaint..color = AppColors.sandal.withValues(alpha: 0.24),
    );
    canvas.drawCircle(
      emblemCenter,
      math.min(w, h) * (0.39 - waveCos * 0.006),
      ringPaint..color = AppColors.primaryLight.withValues(alpha: 0.08),
    );

    // 6. Floating minimal line-art shipping crates flanking bottom-left & top-right
    _drawMiniCrate(
      canvas,
      Offset(w * 0.14, h * 0.24 + wave * 5),
      size: 26,
      color: AppColors.bronze.withValues(alpha: 0.20),
      rotation: -0.18,
    );
    _drawMiniCrate(
      canvas,
      Offset(w * 0.86, h * 0.30 - waveCos * 6),
      size: 32,
      color: AppColors.sandal.withValues(alpha: 0.30),
      rotation: 0.14,
    );
    _drawMiniCrate(
      canvas,
      Offset(w * 0.12, h * 0.61 - wave * 4),
      size: 22,
      color: AppColors.primaryLight.withValues(alpha: 0.14),
      rotation: 0.22,
    );

    // 7. Distant sandalwood curve wave
    final Path backWave = Path()
      ..moveTo(0, h * 0.77 + wave * 5)
      ..cubicTo(
        w * 0.28,
        h * 0.71 - waveCos * 6,
        w * 0.68,
        h * 0.81 + wave * 6,
        w,
        h * 0.73 - waveCos * 4,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      backWave,
      Paint()..color = AppColors.sandal.withValues(alpha: 0.28),
    );

    // 8. Minimalist boutique warehouse shelf silhouettes resting on the back wave
    _drawShelfIllustration(
      canvas,
      baseX: w * 0.10,
      baseY: h * 0.81,
      scale: math.min(w / 420, 1.15),
    );
    _drawCommunityBlocksIllustration(
      canvas,
      baseX: w * 0.80,
      baseY: h * 0.80,
      scale: math.min(w / 420, 1.15),
    );

    // 9. Mid terracotta bronze wave
    final Path midWave = Path()
      ..moveTo(0, h * 0.83 - waveCos * 4)
      ..cubicTo(
        w * 0.35,
        h * 0.89 + wave * 5,
        w * 0.68,
        h * 0.79 - waveCos * 5,
        w,
        h * 0.84 + wave * 4,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      midWave,
      Paint()..color = AppColors.bronze.withValues(alpha: 0.42),
    );

    // 10. Foreground deep espresso hill foundation
    final Path frontWave = Path()
      ..moveTo(0, h * 0.89 + wave * 3)
      ..cubicTo(
        w * 0.32,
        h * 0.86 - wave * 3,
        w * 0.72,
        h * 0.94 + waveCos * 3,
        w,
        h * 0.88 - wave * 3,
      )
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      frontWave,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFF5C3A21),
            Color(0xFF3B2312),
          ],
        ).createShader(Rect.fromLTWH(0, h * 0.85, w, h * 0.15)),
    );
  }

  void _drawMiniCrate(
    Canvas canvas,
    Offset center, {
    required double size,
    required Color color,
    required double rotation,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = color;
    final RRect box = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: size, height: size * 0.82),
      const Radius.circular(5),
    );
    canvas.drawRRect(box, stroke);
    canvas.drawLine(
      Offset(-size * 0.5, -size * 0.14),
      Offset(size * 0.5, -size * 0.14),
      stroke,
    );
    canvas.drawLine(
      Offset(0, -size * 0.41),
      Offset(0, -size * 0.14),
      stroke,
    );
    canvas.restore();
  }

  void _drawShelfIllustration(
    Canvas canvas, {
    required double baseX,
    required double baseY,
    required double scale,
  }) {
    canvas.save();
    canvas.translate(baseX, baseY);
    canvas.scale(scale);

    final Paint rack = Paint()
      ..color = AppColors.primaryLight.withValues(alpha: 0.24)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    // Two vertical uprights and 2 shelf planks
    canvas.drawLine(const Offset(0, 0), const Offset(0, -56), rack);
    canvas.drawLine(const Offset(66, 0), const Offset(66, -56), rack);
    canvas.drawLine(const Offset(-4, -22), const Offset(70, -22), rack);
    canvas.drawLine(const Offset(-4, -46), const Offset(70, -46), rack);

    // Rounded boxes stacked neatly on the shelves
    final Paint boxDark = Paint()
      ..color = AppColors.primaryLight.withValues(alpha: 0.30);
    final Paint boxWarm = Paint()
      ..color = AppColors.sandal.withValues(alpha: 0.52);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(8, -42, 22, 19),
        const Radius.circular(3),
      ),
      boxDark,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, -38, 24, 15),
        const Radius.circular(3),
      ),
      boxWarm,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(10, -64, 18, 17),
        const Radius.circular(3),
      ),
      boxWarm,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(32, -68, 26, 21),
        const Radius.circular(3),
      ),
      boxDark,
    );

    canvas.restore();
  }

  void _drawCommunityBlocksIllustration(
    Canvas canvas, {
    required double baseX,
    required double baseY,
    required double scale,
  }) {
    canvas.save();
    canvas.translate(baseX, baseY);
    canvas.scale(scale);

    // Subtle stacked community storefront / parcel silhouettes
    final Paint p1 = Paint()
      ..color = AppColors.primaryLight.withValues(alpha: 0.25);
    final Paint p2 = Paint()..color = AppColors.sandal.withValues(alpha: 0.48);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-28, -50, 26, 50),
        const Radius.circular(4),
      ),
      p1,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(4, -34, 30, 34),
        const Radius.circular(4),
      ),
      p2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-2, -68, 20, 18),
        const Radius.circular(4),
      ),
      p2,
    );

    // Tiny warm cream window accents
    final Paint win = Paint()
      ..color = const Color(0xFFFFFBF6).withValues(alpha: 0.65);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-20, -40, 10, 8),
        const Radius.circular(2),
      ),
      win,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-20, -24, 10, 8),
        const Radius.circular(2),
      ),
      win,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SplashBackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
