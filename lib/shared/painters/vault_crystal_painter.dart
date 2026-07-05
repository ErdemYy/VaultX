import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class VaultCrystalPainter extends CustomPainter {
  const VaultCrystalPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final center = Offset(width / 2, height / 2);

    final outerGlow = Paint()
      ..color = VaultXColors.premiumGold.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(2, 14),
        width: width * 0.74,
        height: height * 0.84,
      ),
      outerGlow,
    );

    final blueGlow = Paint()
      ..color = VaultXColors.crystalBlue.withValues(alpha: 0.18)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24);
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(-8, -4),
        width: width * 0.66,
        height: height * 0.62,
      ),
      blueGlow,
    );

    final top = Offset(width * 0.5, height * 0.06);
    final upperLeft = Offset(width * 0.2, height * 0.22);
    final upperRight = Offset(width * 0.82, height * 0.23);
    final lowerRight = Offset(width * 0.74, height * 0.74);
    final bottom = Offset(width * 0.5, height * 0.94);
    final lowerLeft = Offset(width * 0.18, height * 0.72);
    final mid = Offset(width * 0.5, height * 0.48);

    final leftFace = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(upperLeft.dx, upperLeft.dy)
      ..lineTo(lowerLeft.dx, lowerLeft.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(mid.dx, mid.dy)
      ..close();

    final rightFace = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(upperRight.dx, upperRight.dy)
      ..lineTo(lowerRight.dx, lowerRight.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(mid.dx, mid.dy)
      ..close();

    final crownFace = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(upperLeft.dx, upperLeft.dy)
      ..lineTo(mid.dx, mid.dy)
      ..lineTo(upperRight.dx, upperRight.dy)
      ..close();

    canvas.drawPath(
      leftFace,
      Paint()
        ..shader = ui.Gradient.linear(upperLeft, bottom, [
          VaultXColors.electricNavy.withValues(alpha: 0.94),
          VaultXColors.deepSpace.withValues(alpha: 0.96),
        ]),
    );
    canvas.drawPath(
      rightFace,
      Paint()
        ..shader = ui.Gradient.linear(upperRight, bottom, [
          VaultXColors.premiumGold.withValues(alpha: 0.72),
          VaultXColors.deepNavy.withValues(alpha: 0.88),
        ]),
    );
    canvas.drawPath(
      crownFace,
      Paint()
        ..shader = ui.Gradient.linear(
          top,
          mid,
          [
            VaultXColors.paleGold.withValues(alpha: 0.9),
            VaultXColors.crystalBlue.withValues(alpha: 0.48),
            VaultXColors.deepNavy.withValues(alpha: 0.72),
          ],
          [0, 0.45, 1],
        ),
    );

    final outline = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(upperRight.dx, upperRight.dy)
      ..lineTo(lowerRight.dx, lowerRight.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(lowerLeft.dx, lowerLeft.dy)
      ..lineTo(upperLeft.dx, upperLeft.dy)
      ..close();

    final edgePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..shader = ui.Gradient.linear(
        top,
        bottom,
        [
          Colors.white.withValues(alpha: 0.78),
          VaultXColors.premiumGold.withValues(alpha: 0.72),
          VaultXColors.crystalBlue.withValues(alpha: 0.48),
        ],
        [0, 0.56, 1],
      );
    canvas.drawPath(outline, edgePaint);

    final facetPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = Colors.white.withValues(alpha: 0.18);
    for (final point in [
      upperLeft,
      upperRight,
      lowerLeft,
      lowerRight,
      bottom,
      top,
    ]) {
      canvas.drawLine(point, mid, facetPaint);
    }

    final doorRect = Rect.fromCenter(
      center: center.translate(0, 12),
      width: width * 0.36,
      height: height * 0.34,
    );
    final doorRRect = RRect.fromRectAndRadius(
      doorRect,
      Radius.circular(width * 0.05),
    );
    canvas.drawRRect(
      doorRRect,
      Paint()
        ..shader = ui.Gradient.linear(doorRect.topLeft, doorRect.bottomRight, [
          VaultXColors.deepSpace.withValues(alpha: 0.92),
          VaultXColors.deepNavy.withValues(alpha: 0.86),
        ]),
    );
    canvas.drawRRect(
      doorRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..color = VaultXColors.paleGold.withValues(alpha: 0.58),
    );

    final lockCenter = doorRect.center;
    final lockRadius = width * 0.07;
    canvas.drawCircle(
      lockCenter,
      lockRadius,
      Paint()
        ..shader = ui.Gradient.radial(
          lockCenter,
          lockRadius,
          [
            VaultXColors.paleGold.withValues(alpha: 0.95),
            VaultXColors.premiumGold.withValues(alpha: 0.6),
            VaultXColors.deepNavy.withValues(alpha: 0.1),
          ],
          [0, 0.58, 1],
        ),
    );
    canvas.drawCircle(
      lockCenter,
      lockRadius * 1.42,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.2),
    );

    final spokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round
      ..color = VaultXColors.deepSpace.withValues(alpha: 0.72);
    for (var i = 0; i < 6; i++) {
      final angle = i * 3.14159 / 3;
      final spoke = Offset(
        lockCenter.dx + math.cos(angle) * lockRadius * 0.72,
        lockCenter.dy + math.sin(angle) * lockRadius * 0.72,
      );
      canvas.drawLine(lockCenter, spoke, spokePaint);
    }

    final glintPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.52);
    canvas.drawLine(
      Offset(width * 0.35, height * 0.18),
      Offset(width * 0.56, height * 0.11),
      glintPaint,
    );
    canvas.drawLine(
      Offset(width * 0.66, height * 0.36),
      Offset(width * 0.72, height * 0.55),
      glintPaint..color = VaultXColors.paleGold.withValues(alpha: 0.36),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
