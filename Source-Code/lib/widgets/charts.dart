import 'dart:math' as math;
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class WorryTrendChart extends StatelessWidget {
  const WorryTrendChart({
    super.key,
    required this.points,
    required this.isMonthly,
  });

  final List<({DateTime date, int total, int resolved})> points;
  final bool isMonthly;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: 190,
      child: CustomPaint(
        painter: _TrendBarPainter(
          points: points,
          isMonthly: isMonthly,
          gridColor: isDark ? AppColors.borderDark : AppColors.borderLight,
          textColor: isDark ? AppColors.mutedDark : AppColors.mutedLight,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _TrendBarPainter extends CustomPainter {
  _TrendBarPainter({
    required this.points,
    required this.isMonthly,
    required this.gridColor,
    required this.textColor,
  });

  final List<({DateTime date, int total, int resolved})> points;
  final bool isMonthly;
  final Color gridColor;
  final Color textColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const topPad = 14.0;
    const bottomPad = 28.0;
    const leftPad = 24.0;
    final chartW = size.width - leftPad - 6;
    final chartH = size.height - topPad - bottomPad;
    final maxVal = math.max(
      3,
      points.fold<int>(0, (prev, e) => math.max(prev, e.total)),
    );

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    final labelStyle = TextStyle(color: textColor, fontSize: 10);

    for (var i = 0; i <= 3; i++) {
      final y = topPad + chartH - (chartH * i / 3);
      canvas.drawLine(Offset(leftPad, y), Offset(size.width, y), gridPaint);
      final value = (maxVal * i / 3).round();
      final tp = TextPainter(
        text: TextSpan(text: '$value', style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    final slotW = chartW / points.length;
    final barW = math.min(isMonthly ? 7.0 : 20.0, slotW * 0.56);

    final totalPaint = Paint()..color = AppColors.lavender.withValues(alpha: 0.35);
    final resolvedPaint = Paint()..color = AppColors.sage;

    final labelStep = isMonthly ? math.max(1, (points.length / 6).floor()) : 1;

    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      final cx = leftPad + slotW * i + slotW / 2;
      final totalH = (p.total / maxVal) * chartH;
      final resolvedH = (p.resolved / maxVal) * chartH;

      final totalRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(cx - barW / 2, topPad + chartH - totalH, barW, totalH),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      );
      canvas.drawRRect(totalRect, totalPaint);

      if (resolvedH > 0) {
        final resRect = RRect.fromRectAndCorners(
          Rect.fromLTWH(
            cx - barW / 2,
            topPad + chartH - resolvedH,
            barW,
            resolvedH,
          ),
          topLeft: const Radius.circular(6),
          topRight: const Radius.circular(6),
        );
        canvas.drawRRect(resRect, resolvedPaint);
      }

      if (i % labelStep == 0 || i == points.length - 1) {
        final label = isMonthly
            ? DateFormat('d').format(p.date)
            : DateFormat('E').format(p.date).substring(0, 2);
        final tp = TextPainter(
          text: TextSpan(text: label, style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(cx - tp.width / 2, topPad + chartH + 8));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrendBarPainter oldDelegate) => true;
}

class OutcomeDonutChart extends StatelessWidget {
  const OutcomeDonutChart({
    super.key,
    required this.didNotHappen,
    required this.partiallyHappened,
    required this.happened,
  });

  final int didNotHappen;
  final int partiallyHappened;
  final int happened;

  @override
  Widget build(BuildContext context) {
    final total = didNotHappen + partiallyHappened + happened;
    final pct = total == 0 ? 0 : ((didNotHappen / total) * 100).round();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: 146,
      height: 146,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(146, 146),
            painter: _DonutPainter(
              values: [didNotHappen, partiallyHappened, happened],
              colors: [AppColors.sage, AppColors.sky, AppColors.peach],
              trackColor:
                  isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                total == 0 ? '—' : '$pct%',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              Text(
                total == 0 ? 'No reviews' : "didn't happen",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 11,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.values,
    required this.colors,
    required this.trackColor,
  });

  final List<int> values;
  final List<Color> colors;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    const strokeWidth = 18.0;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final total = values.fold<int>(0, (sum, v) => sum + v);

    if (total == 0) {
      final track = Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth;
      canvas.drawArc(rect, 0, math.pi * 2, false, track);
      return;
    }

    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;
      final sweep = (values[i] / total) * math.pi * 2;
      final paint = Paint()
        ..color = colors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => true;
}
