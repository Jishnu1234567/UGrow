import 'package:flutter/material.dart';

import '../../../shared/ugrow_design.dart';

class CalorieRing extends StatelessWidget {
  const CalorieRing({
    required this.progress,
    required this.remainingCalories,
    required this.consumedCalories,
    super.key,
  });

  final double progress;
  final int remainingCalories;
  final int consumedCalories;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 292,
      child: CustomPaint(
        painter: _CalorieRingPainter(
          progress: progress,
          color: UGrowColors.lime,
          trackColor: const Color(0xFF111312),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$remainingCalories',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: UGrowColors.lime,
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                    ),
              ),
              Text(
                'KCAL REMAINING',
                style: UGrowText.mono(context, color: Colors.white),
              ),
              Container(
                width: 86,
                height: 1,
                margin: const EdgeInsets.symmetric(vertical: 16),
                color: UGrowColors.muted,
              ),
              Text(
                'GOAL: ${remainingCalories + consumedCalories}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalorieRingPainter extends CustomPainter {
  const _CalorieRingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 10.0;
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - strokeWidth - 14) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.square
      ..color = trackColor;
    canvas.drawArc(rect, -2.25, 4.5, false, trackPaint);

    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.square
      ..color = color;
    canvas.drawArc(rect, -2.0, 4.0 * progress, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _CalorieRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor;
  }
}
