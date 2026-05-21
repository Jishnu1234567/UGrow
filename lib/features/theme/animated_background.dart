import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme_controller.dart';

class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({required this.child, super.key});

  final Widget child;

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeController = context.watch<ThemeController>();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _BackgroundPainter(
            progress: _controller.value,
            effectIndex: themeController.config.animationEffectIndex,
            primary: themeController.seedColor,
            secondary: themeController.accentColor,
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  const _BackgroundPainter({
    required this.progress,
    required this.effectIndex,
    required this.primary,
    required this.secondary,
  });

  final double progress;
  final int effectIndex;
  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final rect = Offset.zero & size;

    paint.shader = LinearGradient(
      colors: [
        const Color(0xFF080B0F),
        Color.lerp(primary, const Color(0xFF080B0F), 0.82)!,
        Color.lerp(secondary, const Color(0xFF080B0F), 0.86)!,
      ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(rect);
    canvas.drawRect(rect, paint);

    final count = 8 + effectIndex;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = primary.withValues(alpha: 0.12);

    for (var i = 0; i < count; i++) {
      final phase = progress * 2 * pi + i;
      final x = (sin(phase * (0.7 + i * 0.03)) * 0.5 + 0.5) * size.width;
      final y = ((i + 1) / (count + 1)) * size.height;
      final radius = 32.0 + (i % 4) * 18 + effectIndex * 1.4;
      canvas.drawCircle(Offset(x, y), radius, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _BackgroundPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.effectIndex != effectIndex ||
        oldDelegate.primary != primary ||
        oldDelegate.secondary != secondary;
  }
}
