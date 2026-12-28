import 'package:flutter/material.dart';

/// Standard keys for Stocka's 7 image-based inventory categories.
class CategoryImageKeys {
  CategoryImageKeys._();

  static const String food = 'food';
  static const String water = 'water';
  static const String medicine = 'medicine';
  static const String firstAid = 'first_aid';
  static const String clothing = 'clothing';
  static const String equipment = 'equipment';
  static const String others = 'others';

  static const List<({String key, String label, int color, IconData icon})>
      all = <({String key, String label, int color, IconData icon})>[
    (
      key: food,
      label: 'Food',
      color: 0xFFB07234,
      icon: Icons.restaurant_rounded,
    ),
    (
      key: water,
      label: 'Water',
      color: 0xFF3E7884,
      icon: Icons.water_drop_rounded,
    ),
    (
      key: medicine,
      label: 'Medicine',
      color: 0xFF9C523B,
      icon: Icons.medication_rounded,
    ),
    (
      key: firstAid,
      label: 'First Aid',
      color: 0xFFA6342E,
      icon: Icons.medical_services_rounded,
    ),
    (
      key: clothing,
      label: 'Clothing',
      color: 0xFF7D5A44,
      icon: Icons.checkroom_rounded,
    ),
    (
      key: equipment,
      label: 'Equipment',
      color: 0xFF4A3728,
      icon: Icons.construction_rounded,
    ),
    (
      key: others,
      label: 'Others',
      color: 0xFF8C735B,
      icon: Icons.category_rounded,
    ),
  ];

  static String resolve(String? imageKey, String categoryName) {
    if (imageKey != null && imageKey.isNotEmpty) return imageKey;
    final String lower = categoryName.toLowerCase();
    if (lower.contains('food') || lower.contains('grocer') || lower.contains('pantry')) {
      return food;
    }
    if (lower.contains('water') || lower.contains('drink') || lower.contains('hydrat')) {
      return water;
    }
    if (lower.contains('medicine') || lower.contains('med') || lower.contains('pharma')) {
      return medicine;
    }
    if (lower.contains('first aid') || lower.contains('aid') || lower.contains('emergency')) {
      return firstAid;
    }
    if (lower.contains('cloth') || lower.contains('apparel') || lower.contains('garment')) {
      return clothing;
    }
    if (lower.contains('equip') || lower.contains('tool') || lower.contains('gear')) {
      return equipment;
    }
    return others;
  }
}

/// Rich vector-illustrated category artwork tailored to Stocka's
/// warm Espresso Brown & Sandalwood aesthetic (crisp at every DPI, offline-ready).
class CategoryArtwork extends StatelessWidget {
  const CategoryArtwork({
    super.key,
    required this.imageKey,
    this.categoryName = '',
    this.accentColor,
    this.borderRadius,
    this.compact = false,
  });

  final String? imageKey;
  final String categoryName;
  final Color? accentColor;
  final BorderRadius? borderRadius;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final String resolved = CategoryImageKeys.resolve(imageKey, categoryName);

    Widget content = CustomPaint(
      painter: _CategoryIllustrationPainter(
        keyName: resolved,
        accentColor: accentColor,
        compact: compact,
      ),
      child: const SizedBox.expand(),
    );

    if (borderRadius != null) {
      content = ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }
}

class _CategoryIllustrationPainter extends CustomPainter {
  _CategoryIllustrationPainter({
    required this.keyName,
    this.accentColor,
    required this.compact,
  });

  final String keyName;
  final Color? accentColor;
  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Rect full = Offset.zero & size;

    // Warm themed background gradients per category
    final List<Color> bgColors = switch (keyName) {
      CategoryImageKeys.food => const <Color>[
          Color(0xFFF6E4CC),
          Color(0xFFE3B987),
        ],
      CategoryImageKeys.water => const <Color>[
          Color(0xFFE1EFF0),
          Color(0xFFB3CFD2),
        ],
      CategoryImageKeys.medicine => const <Color>[
          Color(0xFFF6E3DA),
          Color(0xFFE2BAA8),
        ],
      CategoryImageKeys.firstAid => const <Color>[
          Color(0xFFF9E1DE),
          Color(0xFFE5B4AD),
        ],
      CategoryImageKeys.clothing => const <Color>[
          Color(0xFFF2E6DA),
          Color(0xFFD5B79C),
        ],
      CategoryImageKeys.equipment => const <Color>[
          Color(0xFFE8DFD6),
          Color(0xFFC0A994),
        ],
      _ => const <Color>[
          Color(0xFFF3E9DC),
          Color(0xFFD8C2AA),
        ],
    };

    canvas.drawRect(
      full,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bgColors,
        ).createShader(full),
    );

    // Subtle organic decorative wave & halo
    final Color halo = Colors.white.withValues(alpha: 0.42);
    canvas.drawCircle(Offset(w * 0.22, h * 0.18), h * 0.44, Paint()..color = halo);

    final Color floorTone = (accentColor ?? _defaultAccent(keyName))
        .withValues(alpha: 0.14);
    final Path floor = Path()
      ..moveTo(0, h * 0.78)
      ..quadraticBezierTo(w * 0.5, h * 0.68, w, h * 0.78)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(floor, Paint()..color = floorTone);

    // Scale drawing unit relative to shortest side
    final double s = (w < h ? w : h) * (compact ? 0.62 : 0.66);
    final Offset c = Offset(w * 0.5, h * 0.50);

    // Soft grounding oval shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx, c.dy + s * 0.44),
        width: s * 0.92,
        height: s * 0.16,
      ),
      Paint()..color = const Color(0xFF3E2412).withValues(alpha: 0.14),
    );

    switch (keyName) {
      case CategoryImageKeys.food:
        _drawFood(canvas, c, s);
      case CategoryImageKeys.water:
        _drawWater(canvas, c, s);
      case CategoryImageKeys.medicine:
        _drawMedicine(canvas, c, s);
      case CategoryImageKeys.firstAid:
        _drawFirstAid(canvas, c, s);
      case CategoryImageKeys.clothing:
        _drawClothing(canvas, c, s);
      case CategoryImageKeys.equipment:
        _drawEquipment(canvas, c, s);
      default:
        _drawOthers(canvas, c, s);
    }
  }

  Color _defaultAccent(String key) => switch (key) {
        CategoryImageKeys.food => const Color(0xFFB07234),
        CategoryImageKeys.water => const Color(0xFF3E7884),
        CategoryImageKeys.medicine => const Color(0xFF9C523B),
        CategoryImageKeys.firstAid => const Color(0xFFA6342E),
        CategoryImageKeys.clothing => const Color(0xFF7D5A44),
        CategoryImageKeys.equipment => const Color(0xFF4A3728),
        _ => const Color(0xFF8C735B),
      };

  void _drawFood(Canvas canvas, Offset c, double s) {
    // Artisan loaf / bread dome behind crate
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(c.dx - s * 0.16, c.dy - s * 0.08),
          width: s * 0.56,
          height: s * 0.40,
        ),
        Radius.circular(s * 0.18),
      ),
      Paint()..color = const Color(0xFFB87431),
    );
    // Score lines on loaf
    final Paint score = Paint()
      ..color = const Color(0xFFF6DFB8)
      ..strokeWidth = s * 0.032
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(c.dx - s * 0.28, c.dy - s * 0.20),
      Offset(c.dx - s * 0.20, c.dy - s * 0.10),
      score,
    );
    canvas.drawLine(
      Offset(c.dx - s * 0.12, c.dy - s * 0.22),
      Offset(c.dx - s * 0.04, c.dy - s * 0.11),
      score,
    );

    // Apple / produce orb
    canvas.drawCircle(
      Offset(c.dx + s * 0.24, c.dy - s * 0.04),
      s * 0.18,
      Paint()..color = const Color(0xFFC04E35),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx + s * 0.30, c.dy - s * 0.24),
        width: s * 0.16,
        height: s * 0.09,
      ),
      Paint()..color = const Color(0xFF3E7A47),
    );

    // Warm wooden pantry crate foreground
    final Rect crate = Rect.fromCenter(
      center: Offset(c.dx, c.dy + s * 0.18),
      width: s * 0.90,
      height: s * 0.44,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(crate, Radius.circular(s * 0.08)),
      Paint()..color = const Color(0xFF6B4226),
    );
    canvas.drawLine(
      Offset(crate.left + s * 0.06, crate.center.dy),
      Offset(crate.right - s * 0.06, crate.center.dy),
      Paint()
        ..color = const Color(0xFF472A16)
        ..strokeWidth = s * 0.028,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(c.dx, crate.top + s * 0.10),
          width: s * 0.26,
          height: s * 0.065,
        ),
        Radius.circular(s * 0.04),
      ),
      Paint()..color = const Color(0xFFF6E4CC),
    );
  }

  void _drawWater(Canvas canvas, Offset c, double s) {
    // Tall clean water bottle
    final RRect bottle = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(c.dx - s * 0.10, c.dy + s * 0.06),
        width: s * 0.44,
        height: s * 0.68,
      ),
      Radius.circular(s * 0.11),
    );
    canvas.drawRRect(bottle, Paint()..color = const Color(0xFFF8FCFD));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          bottle.left + s * 0.04,
          c.dy + s * 0.04,
          bottle.width - s * 0.08,
          bottle.bottom - (c.dy + s * 0.08),
        ),
        Radius.circular(s * 0.08),
      ),
      Paint()..color = const Color(0xFF4B919E),
    );
    // Bottle neck & cork/cap
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(c.dx - s * 0.10, bottle.top - s * 0.07),
          width: s * 0.22,
          height: s * 0.13,
        ),
        Radius.circular(s * 0.04),
      ),
      Paint()..color = const Color(0xFF2D6570),
    );
    // Subtle sheen stripe
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          bottle.left + s * 0.08,
          bottle.top + s * 0.10,
          s * 0.06,
          bottle.height * 0.56,
        ),
        Radius.circular(s * 0.03),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );

    // Classic droplet beside bottle
    final Offset d = Offset(c.dx + s * 0.28, c.dy + s * 0.10);
    final Path drop = Path()
      ..moveTo(d.dx, d.dy - s * 0.24)
      ..cubicTo(
        d.dx + s * 0.22,
        d.dy,
        d.dx + s * 0.20,
        d.dy + s * 0.22,
        d.dx,
        d.dy + s * 0.22,
      )
      ..cubicTo(
        d.dx - s * 0.20,
        d.dy + s * 0.22,
        d.dx - s * 0.22,
        d.dy,
        d.dx,
        d.dy - s * 0.24,
      )
      ..close();
    canvas.drawPath(drop, Paint()..color = const Color(0xFF31717E));
    canvas.drawCircle(
      Offset(d.dx - s * 0.055, d.dy + s * 0.06),
      s * 0.035,
      Paint()..color = Colors.white.withValues(alpha: 0.6),
    );
  }

  void _drawMedicine(Canvas canvas, Offset c, double s) {
    // Amber apothecary bottle
    final RRect jar = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(c.dx - s * 0.14, c.dy + s * 0.06),
        width: s * 0.48,
        height: s * 0.64,
      ),
      Radius.circular(s * 0.11),
    );
    canvas.drawRRect(jar, Paint()..color = const Color(0xFF7A3E24));
    // Cream label band
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(jar.center.dx, jar.center.dy + s * 0.03),
        width: jar.width,
        height: s * 0.24,
      ),
      Paint()..color = const Color(0xFFFFF8F0),
    );
    // Cap
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(jar.center.dx, jar.top - s * 0.06),
          width: s * 0.34,
          height: s * 0.13,
        ),
        Radius.circular(s * 0.04),
      ),
      Paint()..color = const Color(0xFFC69C6D),
    );
    // Plus mark on label
    final Paint plus = Paint()
      ..color = const Color(0xFFA6342E)
      ..strokeWidth = s * 0.055
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(jar.center.dx - s * 0.075, jar.center.dy + s * 0.03),
      Offset(jar.center.dx + s * 0.075, jar.center.dy + s * 0.03),
      plus,
    );
    canvas.drawLine(
      Offset(jar.center.dx, jar.center.dy - s * 0.045),
      Offset(jar.center.dx, jar.center.dy + s * 0.105),
      plus,
    );

    // Two-tone angled capsule
    canvas.save();
    canvas.translate(c.dx + s * 0.28, c.dy + s * 0.14);
    canvas.rotate(-0.62);
    final RRect pill = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: s * 0.44, height: s * 0.20),
      Radius.circular(s * 0.10),
    );
    canvas.clipRRect(pill);
    canvas.drawRect(
      Rect.fromLTWH(-s * 0.22, -s * 0.10, s * 0.22, s * 0.20),
      Paint()..color = const Color(0xFFA6342E),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, -s * 0.10, s * 0.22, s * 0.20),
      Paint()..color = const Color(0xFFFFF8F0),
    );
    canvas.restore();
  }

  void _drawFirstAid(Canvas canvas, Offset c, double s) {
    // Handle arc
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(c.dx, c.dy - s * 0.22),
        width: s * 0.34,
        height: s * 0.26,
      ),
      3.14159,
      3.14159,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.065
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF5C3A21),
    );

    // Rounded kit case
    final RRect kit = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(c.dx, c.dy + s * 0.08),
        width: s * 0.86,
        height: s * 0.62,
      ),
      Radius.circular(s * 0.14),
    );
    canvas.drawRRect(kit, Paint()..color = const Color(0xFFA6342E));

    // Cream circle emblem
    canvas.drawCircle(
      kit.center,
      s * 0.20,
      Paint()..color = const Color(0xFFFFF8F0),
    );

    // Red cross
    final Paint cross = Paint()
      ..color = const Color(0xFFA6342E)
      ..strokeWidth = s * 0.085
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(kit.center.dx - s * 0.10, kit.center.dy),
      Offset(kit.center.dx + s * 0.10, kit.center.dy),
      cross,
    );
    canvas.drawLine(
      Offset(kit.center.dx, kit.center.dy - s * 0.10),
      Offset(kit.center.dx, kit.center.dy + s * 0.10),
      cross,
    );

    // Metal latches
    final Paint latch = Paint()..color = const Color(0xFFDAB485);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(kit.left + s * 0.18, kit.top + s * 0.03),
          width: s * 0.10,
          height: s * 0.10,
        ),
        Radius.circular(s * 0.02),
      ),
      latch,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(kit.right - s * 0.18, kit.top + s * 0.03),
          width: s * 0.10,
          height: s * 0.10,
        ),
        Radius.circular(s * 0.02),
      ),
      latch,
    );
  }

  void _drawClothing(Canvas canvas, Offset c, double s) {
    // Stacked folded garments in warm espresso, sandalwood & linen cream
    final List<({double dy, Color color, double w})> folds =
        <({double dy, Color color, double w})>[
      (dy: s * 0.24, color: const Color(0xFF5C3A21), w: s * 0.88),
      (dy: s * 0.06, color: const Color(0xFFC69C6D), w: s * 0.82),
      (dy: -s * 0.12, color: const Color(0xFFFFF7EC), w: s * 0.74),
    ];

    for (final f in folds) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(c.dx, c.dy + f.dy),
            width: f.w,
            height: s * 0.21,
          ),
          Radius.circular(s * 0.08),
        ),
        Paint()..color = f.color,
      );
    }

    // Minimalist bronze hanger hook above stack
    final Paint wire = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.042
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF6B4427);
    final Path hook = Path()
      ..moveTo(c.dx - s * 0.22, c.dy - s * 0.24)
      ..lineTo(c.dx, c.dy - s * 0.36)
      ..lineTo(c.dx + s * 0.22, c.dy - s * 0.24);
    canvas.drawPath(hook, wire);
    canvas.drawLine(
      Offset(c.dx, c.dy - s * 0.36),
      Offset(c.dx, c.dy - s * 0.44),
      wire,
    );
  }

  void _drawEquipment(Canvas canvas, Offset c, double s) {
    // Rugged walnut/espresso toolbox body
    final RRect box = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(c.dx, c.dy + s * 0.12),
        width: s * 0.88,
        height: s * 0.56,
      ),
      Radius.circular(s * 0.11),
    );
    canvas.drawRRect(box, Paint()..color = const Color(0xFF4A3728));

    // Lid seam & handle
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(box.left, box.top, box.width, s * 0.20),
        Radius.circular(s * 0.10),
      ),
      Paint()..color = const Color(0xFF6E513A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(c.dx, box.top - s * 0.06),
          width: s * 0.36,
          height: s * 0.12,
        ),
        Radius.circular(s * 0.05),
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.055
        ..color = const Color(0xFFC69C6D),
    );

    // Sandalwood clasps
    final Paint clasp = Paint()..color = const Color(0xFFDAB485);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(c.dx - s * 0.22, box.top + s * 0.20),
          width: s * 0.11,
          height: s * 0.12,
        ),
        Radius.circular(s * 0.025),
      ),
      clasp,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(c.dx + s * 0.22, box.top + s * 0.20),
          width: s * 0.11,
          height: s * 0.12,
        ),
        Radius.circular(s * 0.025),
      ),
      clasp,
    );

    // Subtle brass wrench emblem centered on toolbox
    final Paint tool = Paint()
      ..color = const Color(0xFFF6E4CC)
      ..strokeWidth = s * 0.06
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(c.dx - s * 0.13, c.dy + s * 0.25),
      Offset(c.dx + s * 0.13, c.dy + s * 0.25),
      tool,
    );
  }

  void _drawOthers(Canvas canvas, Offset c, double s) {
    // Trio of curated kraft supply boxes
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(c.dx - s * 0.18, c.dy + s * 0.16),
          width: s * 0.44,
          height: s * 0.42,
        ),
        Radius.circular(s * 0.08),
      ),
      Paint()..color = const Color(0xFF7B573A),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(c.dx + s * 0.20, c.dy + s * 0.19),
          width: s * 0.40,
          height: s * 0.36,
        ),
        Radius.circular(s * 0.08),
      ),
      Paint()..color = const Color(0xFFC69C6D),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(c.dx + s * 0.02, c.dy - s * 0.14),
          width: s * 0.38,
          height: s * 0.34,
        ),
        Radius.circular(s * 0.08),
      ),
      Paint()..color = const Color(0xFFFFF8EE),
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(c.dx + s * 0.02, c.dy - s * 0.14),
        width: s * 0.08,
        height: s * 0.34,
      ),
      Paint()..color = const Color(0xFF8D5B3C).withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(covariant _CategoryIllustrationPainter oldDelegate) {
    return oldDelegate.keyName != keyName ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.compact != compact;
  }
}
