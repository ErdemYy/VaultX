import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  static const double radius = 8;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: CustomPaint(
          foregroundPainter: const _RefractionBorderPainter(),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.02),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: Colors.white.withValues(alpha: 0.035)),
            ),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

class _RefractionBorderPainter extends CustomPainter {
  const _RefractionBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const radius = GlassPanel.radius;

    final topPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(radius, 0),
        Offset(size.width, 0),
        [
          Colors.white.withValues(alpha: 0.2),
          Colors.white.withValues(alpha: 0),
        ],
      )
      ..strokeWidth = 1.15
      ..style = PaintingStyle.stroke;

    final leftPaint = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, radius),
        Offset(0, size.height),
        [
          Colors.white.withValues(alpha: 0.2),
          Colors.white.withValues(alpha: 0),
        ],
      )
      ..strokeWidth = 1.15
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      const Offset(radius, 0.55),
      Offset(size.width - radius, 0.55),
      topPaint,
    );
    canvas.drawLine(
      const Offset(0.55, radius),
      Offset(0.55, size.height - radius),
      leftPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
