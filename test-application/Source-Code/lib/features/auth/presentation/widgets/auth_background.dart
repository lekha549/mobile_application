import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Soft brown-and-ivory architectural vector background for Stocka auth pages,
/// harmonized with the Splash screen illustration.
class AuthBackground extends StatelessWidget {
  const AuthBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        CustomPaint(
          painter: _AuthBackgroundPainter(isDark: isDark),
        ),
        child,
      ],
    );
  }
}

class _AuthBackgroundPainter extends CustomPainter {
  _AuthBackgroundPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Rect full = Offset.zero & size;

    canvas.drawRect(
      full,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? const <Color>[
                  Color(0xFF1A110C),
                  Color(0xFF140D09),
                  Color(0xFF0E0906),
                ]
              : const <Color>[
                  Color(0xFFFFFCF8),
                  Color(0xFFF9F3EA),
                  Color(0xFFF1E3D2),
                ],
        ).createShader(full),
    );

    // Warm top-right radial halo
    final Offset topRight = Offset(w * 0.9, h * 0.08);
    canvas.drawCircle(
      topRight,
      math.max(w, h) * 0.38,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            AppColors.sandal.withValues(alpha: isDark ? 0.14 : 0.25),
            AppColors.sandal.withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(center: topRight, radius: math.max(w, h) * 0.38),
        ),
    );

    // Top-left espresso curve
    final Path topArch = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.72, 0)
      ..quadraticBezierTo(w * 0.32, h * 0.14, 0, h * 0.24)
      ..close();
    canvas.drawPath(
      topArch,
      Paint()
        ..color = isDark
            ? AppColors.sandal.withValues(alpha: 0.06)
            : AppColors.primaryLight.withValues(alpha: 0.10),
    );

    // Subtle bottom sandalwood & espresso curves
    final Path bottomBack = Path()
      ..moveTo(0, h * 0.86)
      ..cubicTo(w * 0.3, h * 0.80, w * 0.65, h * 0.92, w, h * 0.83)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      bottomBack,
      Paint()
        ..color = AppColors.sandal.withValues(alpha: isDark ? 0.10 : 0.24),
    );

    final Path bottomFront = Path()
      ..moveTo(0, h * 0.92)
      ..cubicTo(w * 0.35, h * 0.89, w * 0.70, h * 0.97, w, h * 0.91)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      bottomFront,
      Paint()
        ..color = isDark
            ? AppColors.bronze.withValues(alpha: 0.16)
            : AppColors.primaryLight.withValues(alpha: 0.88),
    );

    // Subtle dot accents
    final Paint dotPaint = Paint()
      ..color = AppColors.bronze.withValues(alpha: isDark ? 0.08 : 0.09);
    for (double y = 40; y < h * 0.78; y += 34) {
      for (double x = 26; x < w; x += 34) {
        canvas.drawCircle(Offset(x, y), 1.25, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AuthBackgroundPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
