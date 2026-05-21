import 'package:flutter/material.dart';

import '../../../shared/models/weight_entry.dart';
import '../../../shared/ugrow_design.dart';

class WeightLineChart extends StatelessWidget {
  const WeightLineChart({required this.entries, super.key});

  final List<WeightEntry> entries;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      width: double.infinity,
      child: CustomPaint(
        painter: _WeightLinePainter(
          entries: entries,
          color: UGrowColors.lime,
          gridColor: UGrowColors.border,
        ),
      ),
    );
  }
}

class _WeightLinePainter extends CustomPainter {
  const _WeightLinePainter({
    required this.entries,
    required this.color,
    required this.gridColor,
  });

  final List<WeightEntry> entries;
  final Color color;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.4)
      ..strokeWidth = 1;

    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final sourceEntries = entries.length < 2
        ? [
            WeightEntry(
              id: 'demo-1',
              weightKg: 82,
              loggedAt: DateTime(2026, 5),
            ),
            WeightEntry(
              id: 'demo-2',
              weightKg: 80.4,
              loggedAt: DateTime(2026, 5, 12),
            ),
            WeightEntry(
              id: 'demo-3',
              weightKg: 79,
              loggedAt: DateTime(2026, 5, 20),
            ),
          ]
        : entries;

    final minWeight = sourceEntries
        .map((entry) => entry.weightKg)
        .reduce((a, b) => a < b ? a : b);
    final maxWeight = sourceEntries
        .map((entry) => entry.weightKg)
        .reduce((a, b) => a > b ? a : b);
    final range =
        (maxWeight - minWeight).abs() < 0.1 ? 1 : maxWeight - minWeight;

    final path = Path();
    final fillPath = Path();
    for (var i = 0; i < sourceEntries.length; i++) {
      final x = sourceEntries.length == 1
          ? 0.0
          : size.width * i / (sourceEntries.length - 1);
      final normalized = (sourceEntries[i].weightKg - minWeight) / range;
      final y = size.height - 12 - (normalized * (size.height - 30));
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          color.withValues(alpha: 0.36),
          color.withValues(alpha: 0.02),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);
    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()..color = color;
    for (var i = 0; i < sourceEntries.length; i++) {
      final x = sourceEntries.length == 1
          ? 0.0
          : size.width * i / (sourceEntries.length - 1);
      final normalized = (sourceEntries[i].weightKg - minWeight) / range;
      final y = size.height - 12 - (normalized * (size.height - 30));
      canvas.drawCircle(Offset(x, y), 4, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightLinePainter oldDelegate) {
    return oldDelegate.entries != entries ||
        oldDelegate.color != color ||
        oldDelegate.gridColor != gridColor;
  }
}
