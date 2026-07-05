import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class RareCrystalPainter extends CustomPainter {
  const RareCrystalPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final aura = Paint()
      ..color = VaultXColors.crystalBlue.withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 32);
    canvas.drawCircle(center, size.shortestSide * 0.34, aura);

    _drawCrystal(
      canvas,
      Offset(size.width * 0.5, size.height * 0.12),
      Offset(size.width * 0.74, size.height * 0.36),
      Offset(size.width * 0.61, size.height * 0.88),
      Offset(size.width * 0.37, size.height * 0.88),
      Offset(size.width * 0.24, size.height * 0.37),
      1,
    );
    _drawCrystal(
      canvas,
      Offset(size.width * 0.22, size.height * 0.28),
      Offset(size.width * 0.39, size.height * 0.43),
      Offset(size.width * 0.32, size.height * 0.78),
      Offset(size.width * 0.16, size.height * 0.78),
      Offset(size.width * 0.08, size.height * 0.45),
      0.62,
    );
    _drawCrystal(
      canvas,
      Offset(size.width * 0.78, size.height * 0.25),
      Offset(size.width * 0.92, size.height * 0.45),
      Offset(size.width * 0.84, size.height * 0.78),
      Offset(size.width * 0.66, size.height * 0.8),
      Offset(size.width * 0.61, size.height * 0.46),
      0.68,
    );

    final sparkle = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..color = VaultXColors.paleGold.withValues(alpha: 0.78);
    canvas.drawLine(
      Offset(size.width * 0.78, size.height * 0.15),
      Offset(size.width * 0.78, size.height * 0.25),
      sparkle,
    );
    canvas.drawLine(
      Offset(size.width * 0.73, size.height * 0.2),
      Offset(size.width * 0.83, size.height * 0.2),
      sparkle,
    );
  }

  void _drawCrystal(
    Canvas canvas,
    Offset top,
    Offset rightTop,
    Offset rightBottom,
    Offset leftBottom,
    Offset leftTop,
    double opacity,
  ) {
    final mid = Offset(
      (top.dx + leftBottom.dx + rightBottom.dx) / 3,
      (top.dy + leftBottom.dy + rightBottom.dy) / 3,
    );

    final body = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(rightTop.dx, rightTop.dy)
      ..lineTo(rightBottom.dx, rightBottom.dy)
      ..lineTo(leftBottom.dx, leftBottom.dy)
      ..lineTo(leftTop.dx, leftTop.dy)
      ..close();

    canvas.drawPath(
      body,
      Paint()
        ..shader = ui.Gradient.linear(
          top,
          rightBottom,
          [
            VaultXColors.paleGold.withValues(alpha: 0.72 * opacity),
            VaultXColors.crystalBlue.withValues(alpha: 0.44 * opacity),
            VaultXColors.deepNavy.withValues(alpha: 0.76 * opacity),
          ],
          [0, 0.48, 1],
        ),
    );

    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = Colors.white.withValues(alpha: 0.32 * opacity);
    canvas.drawPath(body, edge);

    final facet = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = Colors.white.withValues(alpha: 0.16 * opacity);
    for (final point in [top, rightTop, rightBottom, leftBottom, leftTop]) {
      canvas.drawLine(point, mid, facet);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
