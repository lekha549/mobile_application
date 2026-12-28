import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Custom geometric isometric inventory box logo mark for Stocka,
/// crafted with Espresso Brown & Warm Sandalwood surfaces and a subtle
/// shield-check seal representing "Smart Inventory, Safe Communities".
class StockaLogoMark extends StatelessWidget {
  const StockaLogoMark({
    super.key,
    this.size = 112,
    this.showBadgeContainer = true,
  });

  final double size;
  final bool showBadgeContainer;

  @override
  Widget build(BuildContext context) {
    final Widget artwork = SizedBox(
      width: showBadgeContainer ? size * 0.72 : size,
      height: showBadgeContainer ? size * 0.72 : size,
      child: CustomPaint(
        painter: _StockaBoxLogoPainter(),
      ),
    );

    if (!showBadgeContainer) return artwork;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFFFFCF8),
            Color(0xFFF6EADE),
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: AppColors.sandal.withValues(alpha: 0.55),
          width: 1.5,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primaryLight.withValues(alpha: 0.20),
            blurRadius: size * 0.28,
            offset: Offset(0, size * 0.11),
          ),
          BoxShadow(
            color: AppColors.sandal.withValues(alpha: 0.25),
            blurRadius: size * 0.16,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: artwork,
    );
  }
}

class _StockaBoxLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Offset center = Offset(w * 0.5, h * 0.51);

    final double rx = w * 0.39;
    final double ry = h * 0.21;
    final double bodyH = h * 0.34;

    // Soft ground shadow underneath the isometric box
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + bodyH + ry * 0.62),
        width: rx * 1.65,
        height: ry * 0.62,
      ),
      Paint()
        ..color = AppColors.primaryLight.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    // Isometric box vertices
    final Offset top = Offset(center.dx, center.dy - ry);
    final Offset left = Offset(center.dx - rx, center.dy);
    final Offset right = Offset(center.dx + rx, center.dy);
    final Offset inner = Offset(center.dx, center.dy + ry * 0.96);

    final Offset bottomLeft = Offset(left.dx, left.dy + bodyH);
    final Offset bottomRight = Offset(right.dx, right.dy + bodyH);
    final Offset bottomCenter = Offset(inner.dx, inner.dy + bodyH);

    // Open lid flaps subtly rising from top-left and top-right edges
    final Path backFlapLeft = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(left.dx + rx * 0.24, left.dy - ry * 0.72)
      ..lineTo(top.dx + rx * 0.14, top.dy - ry * 0.42)
      ..close();
    canvas.drawPath(
      backFlapLeft,
      Paint()..color = const Color(0xFFD7B286),
    );

    final Path backFlapRight = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(right.dx - rx * 0.24, right.dy - ry * 0.72)
      ..lineTo(top.dx - rx * 0.14, top.dy - ry * 0.42)
      ..close();
    canvas.drawPath(
      backFlapRight,
      Paint()..color = const Color(0xFFE7CAA4),
    );

    // Top face (warm luminous sandalwood)
    final Path topFace = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(inner.dx, inner.dy)
      ..lineTo(left.dx, left.dy)
      ..close();
    canvas.drawPath(
      topFace,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFF3DFC5),
            Color(0xFFD9B07F),
          ],
        ).createShader(Rect.fromPoints(left, right)),
    );

    // Left face (rich espresso brown)
    final Path leftFace = Path()
      ..moveTo(left.dx, left.dy)
      ..lineTo(inner.dx, inner.dy)
      ..lineTo(bottomCenter.dx, bottomCenter.dy)
      ..lineTo(bottomLeft.dx, bottomLeft.dy)
      ..close();
    canvas.drawPath(
      leftFace,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            const Color(0xFF6B4427),
            AppColors.primaryLight,
            const Color(0xFF3F2513),
          ],
        ).createShader(Rect.fromPoints(left, bottomCenter)),
    );

    // Right face (warm terracotta bronze)
    final Path rightFace = Path()
      ..moveTo(inner.dx, inner.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(bottomRight.dx, bottomRight.dy)
      ..lineTo(bottomCenter.dx, bottomCenter.dy)
      ..close();
    canvas.drawPath(
      rightFace,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Color(0xFFA7754B),
            Color(0xFF845435),
          ],
        ).createShader(Rect.fromPoints(inner, bottomRight)),
    );

    // Signature sandalwood packing tape stripe across top face into left face
    final Offset t1 = Offset.lerp(top, right, 0.38)!;
    final Offset t2 = Offset.lerp(top, right, 0.62)!;
    final Offset t3 = Offset.lerp(left, inner, 0.62)!;
    final Offset t4 = Offset.lerp(left, inner, 0.38)!;
    final Path topTape = Path()
      ..moveTo(t1.dx, t1.dy)
      ..lineTo(t2.dx, t2.dy)
      ..lineTo(t3.dx, t3.dy)
      ..lineTo(t4.dx, t4.dy)
      ..close();
    canvas.drawPath(
      topTape,
      Paint()..color = const Color(0xFFFFF8EE).withValues(alpha: 0.78),
    );

    // Continuation of tape ribbon down the left face
    final Offset lf1 = Offset(t4.dx, t4.dy);
    final Offset lf2 = Offset(t3.dx, t3.dy);
    final Path leftTape = Path()
      ..moveTo(lf1.dx, lf1.dy)
      ..lineTo(lf2.dx, lf2.dy)
      ..lineTo(lf2.dx, lf2.dy + bodyH * 0.42)
      ..lineTo(lf1.dx, lf1.dy + bodyH * 0.42)
      ..close();
    canvas.drawPath(
      leftTape,
      Paint()..color = const Color(0xFFEBD2B1).withValues(alpha: 0.90),
    );

    // Subtle crisp edge highlights for architectural precision
    final Paint edgeHighlight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFFFFF9F0).withValues(alpha: 0.55);
    canvas.drawLine(left, inner, edgeHighlight);
    canvas.drawLine(inner, right, edgeHighlight);
    canvas.drawLine(inner, bottomCenter, edgeHighlight);

    // Outer subtle contour around the box body
    final Paint boxStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xFF3E2412).withValues(alpha: 0.42);
    canvas.drawPath(
      Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(right.dx, right.dy)
        ..lineTo(bottomRight.dx, bottomRight.dy)
        ..lineTo(bottomCenter.dx, bottomCenter.dy)
        ..lineTo(bottomLeft.dx, bottomLeft.dy)
        ..lineTo(left.dx, left.dy)
        ..close(),
      boxStroke,
    );

    // Small circular sage-and-gold shield checkmark badge ("Safe Communities")
    final Offset sealCenter = Offset(
      center.dx + rx * 0.62,
      center.dy + bodyH * 0.80,
    );
    final double sealR = w * 0.145;

    canvas.drawCircle(
      sealCenter,
      sealR + 2.2,
      Paint()..color = const Color(0xFFFFFCF7),
    );
    canvas.drawCircle(
      sealCenter,
      sealR,
      Paint()..color = AppColors.success,
    );

    final Path check = Path()
      ..moveTo(sealCenter.dx - sealR * 0.42, sealCenter.dy + sealR * 0.02)
      ..lineTo(sealCenter.dx - sealR * 0.10, sealCenter.dy + sealR * 0.34)
      ..lineTo(sealCenter.dx + sealR * 0.44, sealCenter.dy - sealR * 0.28);
    canvas.drawPath(
      check,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = sealR * 0.26
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFFFFFBF6),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
