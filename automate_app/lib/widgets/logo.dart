import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Vector recreation of the Automate logo (A + red arrow swoosh) with wordmark.
class AutomateLogo extends StatelessWidget {
  final double size;
  final bool showTagline;
  const AutomateLogo({super.key, this.size = 1, this.showTagline = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 110 * size,
          height: 90 * size,
          child: CustomPaint(painter: _MarkPainter()),
        ),
        SizedBox(height: 2 * size),
        Text.rich(
          TextSpan(children: [
            TextSpan(
                text: 'Auto',
                style: TextStyle(color: Colors.white, fontSize: 44 * size)),
            TextSpan(
                text: 'mate',
                style: TextStyle(color: AppColors.red, fontSize: 44 * size)),
          ]),
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: -1,
            height: 1.1,
          ),
        ),
        if (showTagline) ...[
          SizedBox(height: 6 * size),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 1, color: AppColors.border),
              const SizedBox(width: 12),
              const Text('Trade  •  Analyze  •  Grow',
                  style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 15,
                      letterSpacing: 0.6)),
              const SizedBox(width: 12),
              Container(width: 40, height: 1, color: AppColors.border),
            ],
          ),
        ],
      ],
    );
  }
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;

    // Silver "A"
    final aPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Colors.white, Color(0xFF9EA3AD)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    final a = Path()
      ..moveTo(w * 0.10, h * 0.98)
      ..lineTo(w * 0.42, h * 0.04)
      ..lineTo(w * 0.62, h * 0.04)
      ..lineTo(w * 0.94, h * 0.98)
      ..lineTo(w * 0.76, h * 0.98)
      ..lineTo(w * 0.52, h * 0.30)
      ..lineTo(w * 0.28, h * 0.98)
      ..close();
    canvas.drawPath(a, aPaint);

    // Red swoosh
    final redPaint = Paint()
      ..shader = const LinearGradient(
        colors: [AppColors.redDark, AppColors.red],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    final swoosh = Path()
      ..moveTo(w * 0.02, h * 0.98)
      ..quadraticBezierTo(w * 0.40, h * 0.78, w * 0.74, h * 0.34)
      ..lineTo(w * 0.70, h * 0.50)
      ..quadraticBezierTo(w * 0.40, h * 0.88, w * 0.02, h * 0.98)
      ..close();
    canvas.drawPath(swoosh, redPaint);

    // Arrow head
    final tip = Offset(w * 0.98, h * 0.20);
    final head = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(w * 0.68, h * 0.26)
      ..lineTo(w * 0.78, h * 0.36)
      ..lineTo(w * 0.80, h * 0.50)
      ..close();
    canvas.drawPath(head, redPaint);
    // Tiny shine
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.55),
      math.min(w, h) * 0.0,
      Paint(),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
