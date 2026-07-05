import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_theme.dart';

class SafeCrackerDial extends StatefulWidget {
  const SafeCrackerDial({super.key, this.onUnlocked, this.targetDegrees});

  final VoidCallback? onUnlocked;
  final double? targetDegrees;

  @override
  State<SafeCrackerDial> createState() => _SafeCrackerDialState();
}

class _SafeCrackerDialState extends State<SafeCrackerDial>
    with SingleTickerProviderStateMixin {
  static const _holdThresholdDegrees = 5.0;
  static const _proximityRangeDegrees = 70.0;

  late final AnimationController _holdController;
  late final double _targetDegrees;

  double _dialDegrees = 0;
  double _mechanicalDegrees = 0;
  double? _lastTouchDegrees;
  int? _lastHapticTick;
  var _unlocked = false;

  @override
  void initState() {
    super.initState();
    _targetDegrees = _normalizeDegrees(
      widget.targetDegrees ?? math.Random().nextInt(360).toDouble(),
    );
    _holdController =
        AnimationController(vsync: this, duration: const Duration(seconds: 1))
          ..addListener(() {
            if (mounted) {
              setState(() {});
            }
          })
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && _isInsideUnlockWindow) {
              _unlockVault();
            }
          });
  }

  @override
  void dispose() {
    _holdController.dispose();
    super.dispose();
  }

  double get _distanceToTarget {
    final delta = (_normalizeDegrees(_dialDegrees) - _targetDegrees).abs();
    return math.min(delta, 360 - delta);
  }

  bool get _isInsideUnlockWindow => _distanceToTarget <= _holdThresholdDegrees;

  double get _proximity {
    final raw = 1 - (_distanceToTarget / _proximityRangeDegrees);
    return raw.clamp(0.0, 1.0).toDouble();
  }

  Color get _glowColor {
    final goldPull = math.pow(_proximity, 1.35).toDouble();
    return Color.lerp(
      VaultXColors.deepNavy,
      VaultXColors.premiumGold,
      goldPull,
    )!;
  }

  void _handlePanStart(DragStartDetails details, Size size) {
    _lastTouchDegrees = _pointToDegrees(details.localPosition, size);
    _lastHapticTick = (_mechanicalDegrees / 10).floor();
  }

  void _handlePanUpdate(DragUpdateDetails details, Size size) {
    final previousTouchDegrees = _lastTouchDegrees;
    if (previousTouchDegrees == null || _unlocked) {
      return;
    }

    final currentTouchDegrees = _pointToDegrees(details.localPosition, size);
    final delta = _shortestSignedDelta(
      previousTouchDegrees,
      currentTouchDegrees,
    );

    _mechanicalDegrees += delta;
    _dialDegrees = _normalizeDegrees(_mechanicalDegrees);
    _lastTouchDegrees = currentTouchDegrees;

    final tick = (_mechanicalDegrees / 10).floor();
    if (tick != _lastHapticTick) {
      _lastHapticTick = tick;
      HapticFeedback.selectionClick();
    }

    _syncHoldState();
    setState(() {});
  }

  void _handlePanEnd() {
    _lastTouchDegrees = null;
    _syncHoldState();
  }

  void _syncHoldState() {
    if (_unlocked) {
      return;
    }

    if (_isInsideUnlockWindow) {
      if (!_holdController.isAnimating && !_holdController.isCompleted) {
        _holdController.forward();
      }
      return;
    }

    if (_holdController.value > 0) {
      _holdController.reset();
    }
  }

  Future<void> _unlockVault() async {
    if (_unlocked) {
      return;
    }

    setState(() => _unlocked = true);
    await SystemSound.play(SystemSoundType.click);
    await HapticFeedback.heavyImpact();
    widget.onUnlocked?.call();
  }

  @override
  Widget build(BuildContext context) {
    final resonance = (_proximity * 100).round();

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size.square(constraints.biggest.shortestSide);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (details) => _handlePanStart(details, size),
          onPanUpdate: (details) => _handlePanUpdate(details, size),
          onPanEnd: (_) => _handlePanEnd(),
          onPanCancel: _handlePanEnd,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedContainer(
                duration: 120.ms,
                curve: Curves.easeOutCubic,
                width: size.width * 0.92,
                height: size.height * 0.92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      _glowColor.withValues(alpha: 0.32),
                      _glowColor.withValues(alpha: 0.13),
                      Colors.transparent,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _glowColor.withValues(alpha: 0.32),
                      blurRadius: 58,
                      spreadRadius: _unlocked ? 8 : 2 + (_proximity * 5),
                    ),
                  ],
                ),
              ),
              Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.001)
                      ..rotateX(0.14)
                      ..rotateZ(_dialDegrees * math.pi / 180),
                    child: RepaintBoundary(
                      child: CustomPaint(
                        size: size,
                        painter: _SafeCrackerDialPainter(
                          proximity: _proximity,
                          unlocked: _unlocked,
                        ),
                      ),
                    ),
                  )
                  .animate(target: _unlocked ? 1 : 0)
                  .scale(
                    begin: const Offset(1, 1),
                    end: const Offset(1.035, 1.035),
                    duration: 180.ms,
                    curve: Curves.easeOutBack,
                  )
                  .moveY(
                    begin: 0,
                    end: -5,
                    duration: 180.ms,
                    curve: Curves.easeOutCubic,
                  ),
              Positioned(
                top: size.height * 0.035,
                child: _DialPointer(glowColor: _glowColor),
              ),
              _DialCore(
                resonance: resonance,
                holdProgress: _holdController.value,
                unlocked: _unlocked,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DialPointer extends StatelessWidget {
  const _DialPointer({required this.glowColor});

  final Color glowColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(38, 34),
      painter: _DialPointerPainter(glowColor: glowColor),
    );
  }
}

class _DialCore extends StatelessWidget {
  const _DialCore({
    required this.resonance,
    required this.holdProgress,
    required this.unlocked,
  });

  final int resonance;
  final double holdProgress;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: 132,
      height: 132,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFF12214D), Color(0xFF091227), Color(0xFF03050D)],
        ),
        border: Border.all(
          color: unlocked
              ? VaultXColors.premiumGold.withValues(alpha: 0.64)
              : Colors.white.withValues(alpha: 0.09),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: VaultXColors.deepSpace.withValues(alpha: 0.72),
            blurRadius: 24,
            spreadRadius: 4,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.square(
            dimension: 112,
            child: CircularProgressIndicator(
              value: unlocked ? 1 : holdProgress,
              strokeWidth: 2.2,
              backgroundColor: Colors.white.withValues(alpha: 0.04),
              valueColor: AlwaysStoppedAnimation<Color>(
                unlocked
                    ? VaultXColors.premiumGold
                    : VaultXColors.premiumGold.withValues(alpha: 0.7),
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                unlocked ? Icons.lock_open_rounded : Icons.lock_rounded,
                color: unlocked
                    ? VaultXColors.premiumGold
                    : VaultXColors.porcelain.withValues(alpha: 0.7),
                size: 24,
              ),
              const SizedBox(height: 6),
              Text(
                unlocked ? 'OPEN' : '$resonance%',
                style: textTheme.titleLarge?.copyWith(
                  color: VaultXColors.porcelain,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                unlocked ? 'VAULT' : 'RESONANCE',
                style: textTheme.labelSmall?.copyWith(
                  color: VaultXColors.paleGold.withValues(alpha: 0.62),
                  letterSpacing: 0.9,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SafeCrackerDialPainter extends CustomPainter {
  const _SafeCrackerDialPainter({
    required this.proximity,
    required this.unlocked,
  });

  final double proximity;
  final bool unlocked;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide / 2;
    final outerRadius = radius * 0.89;
    final innerRadius = radius * 0.58;
    final goldPulse = unlocked ? 1.0 : math.pow(proximity, 1.25).toDouble();

    final facePaint = Paint()
      ..shader = ui.Gradient.radial(
        center,
        outerRadius,
        [
          const Color(0xFF18264F),
          VaultXColors.deepNavy.withValues(alpha: 0.78),
          VaultXColors.deepSpace.withValues(alpha: 0.98),
        ],
        [0, 0.54, 1],
      );
    canvas.drawCircle(center, outerRadius, facePaint);

    final outerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.045
      ..shader = ui.Gradient.sweep(
        center,
        [
          VaultXColors.deepNavy.withValues(alpha: 0.9),
          VaultXColors.premiumGold.withValues(alpha: 0.24 + goldPulse * 0.5),
          Colors.white.withValues(alpha: 0.24),
          VaultXColors.deepNavy.withValues(alpha: 0.9),
        ],
        [0, 0.34, 0.48, 1],
      );
    canvas.drawCircle(center, outerRadius, outerRing);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: 0.08);
    canvas.drawCircle(center, radius * 0.74, trackPaint);
    canvas.drawCircle(center, innerRadius, trackPaint);

    for (var index = 0; index < 72; index++) {
      final angle = (index / 72) * math.pi * 2 - math.pi / 2;
      final isMajor = index % 6 == 0;
      final isMedium = index % 2 == 0;
      final tickLength = isMajor
          ? radius * 0.13
          : isMedium
          ? radius * 0.085
          : radius * 0.055;
      final tickWidth = isMajor ? 2.1 : 1.0;
      final startRadius = outerRadius - radius * 0.07;
      final start =
          center + Offset(math.cos(angle), math.sin(angle)) * startRadius;
      final end =
          center +
          Offset(math.cos(angle), math.sin(angle)) * (startRadius - tickLength);

      final tickPaint = Paint()
        ..strokeWidth = tickWidth
        ..strokeCap = StrokeCap.round
        ..color = isMajor
            ? Color.lerp(
                VaultXColors.porcelain.withValues(alpha: 0.46),
                VaultXColors.premiumGold.withValues(alpha: 0.88),
                goldPulse,
              )!
            : Colors.white.withValues(alpha: isMedium ? 0.2 : 0.11);
      canvas.drawLine(start, end, tickPaint);
    }

    _drawNumbers(canvas, size, center, radius);
    _drawMechanicalDetails(canvas, center, radius, goldPulse);
  }

  void _drawNumbers(Canvas canvas, Size size, Offset center, double radius) {
    for (var value = 0; value < 360; value += 30) {
      final angle = (value - 90) * math.pi / 180;
      final position =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius * 0.66);
      final textPainter = TextPainter(
        text: TextSpan(
          text: value.toString().padLeft(3, '0'),
          style: TextStyle(
            color: value % 90 == 0
                ? VaultXColors.paleGold.withValues(alpha: 0.78)
                : VaultXColors.porcelain.withValues(alpha: 0.46),
            fontSize: size.shortestSide * 0.033,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        position - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  void _drawMechanicalDetails(
    Canvas canvas,
    Offset center,
    double radius,
    double goldPulse,
  ) {
    final notchPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = VaultXColors.crystalBlue.withValues(alpha: 0.12);

    for (var index = 0; index < 8; index++) {
      final angle = (index / 8) * math.pi * 2;
      final start =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius * 0.36);
      final end =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius * 0.49);
      canvas.drawLine(start, end, notchPaint);
    }

    final arcRect = Rect.fromCircle(center: center, radius: radius * 0.79);
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..color = VaultXColors.premiumGold.withValues(
        alpha: 0.18 + goldPulse * 0.4,
      );

    canvas.drawArc(arcRect, -math.pi * 0.56, math.pi * 0.32, false, arcPaint);
    canvas.drawArc(arcRect, math.pi * 0.44, math.pi * 0.32, false, arcPaint);

    final centralRingPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..shader = ui.Gradient.sweep(
        center,
        [
          VaultXColors.deepNavy.withValues(alpha: 0.34),
          VaultXColors.premiumGold.withValues(alpha: 0.38 + goldPulse * 0.34),
          VaultXColors.deepNavy.withValues(alpha: 0.34),
        ],
        [0, 0.54, 1],
      );
    canvas.drawCircle(center, radius * 0.43, centralRingPaint);
  }

  @override
  bool shouldRepaint(covariant _SafeCrackerDialPainter oldDelegate) {
    return proximity != oldDelegate.proximity ||
        unlocked != oldDelegate.unlocked;
  }
}

class _DialPointerPainter extends CustomPainter {
  const _DialPointerPainter({required this.glowColor});

  final Color glowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(size.width * 0.1, size.height * 0.08)
      ..quadraticBezierTo(
        size.width / 2,
        0,
        size.width * 0.9,
        size.height * 0.08,
      )
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = glowColor.withValues(alpha: 0.42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(size.width / 2, 0),
          Offset(size.width / 2, size.height),
          [
            VaultXColors.paleGold.withValues(alpha: 0.92),
            VaultXColors.premiumGold.withValues(alpha: 0.46),
            VaultXColors.deepNavy.withValues(alpha: 0.4),
          ],
          [0, 0.58, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _DialPointerPainter oldDelegate) {
    return glowColor != oldDelegate.glowColor;
  }
}

double _normalizeDegrees(double degrees) {
  final normalized = degrees % 360;
  return normalized < 0 ? normalized + 360 : normalized;
}

double _shortestSignedDelta(double from, double to) {
  final delta = (to - from + 540) % 360 - 180;
  return delta == -180 ? 180 : delta;
}

double _pointToDegrees(Offset point, Size size) {
  final center = Offset(size.width / 2, size.height / 2);
  final radians = math.atan2(point.dy - center.dy, point.dx - center.dx);
  return _normalizeDegrees(radians * 180 / math.pi + 90);
}
