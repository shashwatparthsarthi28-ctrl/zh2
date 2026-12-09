import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Subtle dotted "world map" style backdrop + dark waves used on all screens.
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: AppColors.bg)),
        const Positioned.fill(child: CustomPaint(painter: _DotsPainter())),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.bg.withValues(alpha: 0.2),
                  AppColors.bg.withValues(alpha: 0.92),
                  AppColors.bg,
                ],
                stops: const [0, 0.45, 1],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFF3A3F4B).withValues(alpha: 0.35);
    const gap = 9.0;
    final rows = (size.height * 0.32 / gap).floor();
    final cols = (size.width / gap).floor();
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        // Pseudo-continents via layered sine noise.
        final x = c / cols, y = r / rows;
        final v = math.sin(x * 9 + 1) * math.cos(y * 6 + x * 3) +
            math.sin(x * 17) * 0.35;
        if (v > 0.15) canvas.drawCircle(Offset(c * gap, r * gap), 1.4, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? color;
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surface.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor ?? AppColors.border),
      ),
      child: child,
    );
  }
}
