import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/inventory_summary.dart';

class StockTrendChart extends StatelessWidget {
  const StockTrendChart({
    super.key,
    required this.stats,
    this.height = 170,
  });

  final List<DailyMovementStat> stats;
  final double height;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool hasData = stats.any(
      (DailyMovementStat s) => s.stockInUnits > 0 || s.stockOutUnits > 0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            _LegendDot(color: AppColors.success, label: 'Stock In'),
            const SizedBox(width: 16),
            _LegendDot(color: AppColors.danger, label: 'Stock Out'),
            const Spacer(),
            Text(
              'Last 7 days',
              style: textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (!hasData)
          SizedBox(
            height: height - 30,
            child: Center(
              child: Text(
                'No movement activity in the last 7 days.',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          SizedBox(
            height: height,
            width: double.infinity,
            child: CustomPaint(
              painter: _GroupedBarPainter(
                stats: stats,
                inColor: AppColors.success,
                outColor: AppColors.danger,
                labelColor: scheme.onSurfaceVariant,
                gridColor: scheme.outlineVariant.withValues(alpha: 0.4),
              ),
            ),
          ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _GroupedBarPainter extends CustomPainter {
  _GroupedBarPainter({
    required this.stats,
    required this.inColor,
    required this.outColor,
    required this.labelColor,
    required this.gridColor,
  });

  final List<DailyMovementStat> stats;
  final Color inColor;
  final Color outColor;
  final Color labelColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (stats.isEmpty) return;

    const double bottomLabelHeight = 24;
    const double topPad = 12;
    final double chartHeight = size.height - bottomLabelHeight - topPad;

    int maxVal = 1;
    for (final DailyMovementStat s in stats) {
      maxVal = math.max(maxVal, math.max(s.stockInUnits, s.stockOutUnits));
    }

    final Paint gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (int i = 0; i <= 3; i++) {
      final double y = topPad + (chartHeight * i / 3);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final double groupWidth = size.width / stats.length;
    final double barWidth = math.min(14, (groupWidth * 0.62) / 2);
    const double barGap = 4;

    final Paint inPaint = Paint()..color = inColor;
    final Paint outPaint = Paint()..color = outColor;
    final DateFormat dayFmt = DateFormat('E');

    for (int i = 0; i < stats.length; i++) {
      final DailyMovementStat s = stats[i];
      final double centerX = groupWidth * i + groupWidth / 2;

      final double inH = (s.stockInUnits / maxVal) * chartHeight;
      final double outH = (s.stockOutUnits / maxVal) * chartHeight;

      final Rect inRect = Rect.fromLTWH(
        centerX - barWidth - barGap / 2,
        topPad + chartHeight - inH,
        barWidth,
        inH,
      );
      final Rect outRect = Rect.fromLTWH(
        centerX + barGap / 2,
        topPad + chartHeight - outH,
        barWidth,
        outH,
      );

      if (s.stockInUnits > 0) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            inRect,
            topLeft: const Radius.circular(4),
            topRight: const Radius.circular(4),
          ),
          inPaint,
        );
      }
      if (s.stockOutUnits > 0) {
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            outRect,
            topLeft: const Radius.circular(4),
            topRight: const Radius.circular(4),
          ),
          outPaint,
        );
      }

      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: dayFmt.format(s.date).substring(0, 2),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: labelColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(centerX - tp.width / 2, size.height - bottomLabelHeight + 6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GroupedBarPainter oldDelegate) {
    return oldDelegate.stats != stats ||
        oldDelegate.inColor != inColor ||
        oldDelegate.outColor != outColor;
  }
}
