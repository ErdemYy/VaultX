import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_theme.dart';

class CrystalCore extends StatefulWidget {
  const CrystalCore({
    super.key,
    this.onWeakPointFractured,
    this.onShatterFlash,
    this.onCompleted,
  });

  final VoidCallback? onWeakPointFractured;
  final VoidCallback? onShatterFlash;
  final VoidCallback? onCompleted;

  @override
  State<CrystalCore> createState() => _CrystalCoreState();
}

class _CrystalCoreState extends State<CrystalCore>
    with TickerProviderStateMixin {
  late final AnimationController _reflectionController;
  late final AnimationController _particleController;
  late final List<_WeakPoint> _weakPoints;

  List<_ParticleRay> _particleRays = const [];
  Offset _particleOrigin = Offset.zero;
  var _shattered = false;
  var _rewardRevealed = false;
  var _shakeVersion = 0;

  @override
  void initState() {
    super.initState();
    _reflectionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );
    _weakPoints = _createWeakPoints();
  }

  @override
  void dispose() {
    _reflectionController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  List<_WeakPoint> _createWeakPoints() {
    final random = math.Random();
    final anchors = [
      const _NodeAnchor(
        min: Offset(0.42, 0.2),
        max: Offset(0.57, 0.31),
        faceIndex: 0,
      ),
      const _NodeAnchor(
        min: Offset(0.25, 0.39),
        max: Offset(0.39, 0.54),
        faceIndex: 1,
      ),
      const _NodeAnchor(
        min: Offset(0.62, 0.41),
        max: Offset(0.76, 0.57),
        faceIndex: 2,
      ),
      const _NodeAnchor(
        min: Offset(0.42, 0.66),
        max: Offset(0.58, 0.79),
        faceIndex: 3,
      ),
    ]..shuffle(random);
    final count = 3 + random.nextInt(2);

    return anchors
        .take(count)
        .map((anchor) {
          final x =
              anchor.min.dx +
              random.nextDouble() * (anchor.max.dx - anchor.min.dx);
          final y =
              anchor.min.dy +
              random.nextDouble() * (anchor.max.dy - anchor.min.dy);
          return _WeakPoint(
            position: Offset(x, y),
            faceIndex: anchor.faceIndex,
          );
        })
        .toList(growable: false);
  }

  void _handleTapDown(TapDownDetails details, Size size) {
    if (_shattered) {
      return;
    }

    final hitIndex = _findHitWeakPoint(details.localPosition, size);
    if (hitIndex == null) {
      return;
    }

    final weakPoint = _weakPoints[hitIndex];
    if (weakPoint.fractured) {
      return;
    }

    HapticFeedback.heavyImpact();
    widget.onWeakPointFractured?.call();

    setState(() {
      weakPoint.fractured = true;
      _particleOrigin = details.localPosition;
      _particleRays = _createParticleRays();
    });
    _particleController.forward(from: 0);

    if (_weakPoints.every((point) => point.fractured)) {
      _triggerClimax();
    }
  }

  int? _findHitWeakPoint(Offset tap, Size size) {
    final hitRadius = size.shortestSide * 0.052;

    for (var index = 0; index < _weakPoints.length; index++) {
      final weakPoint = _weakPoints[index];
      if (weakPoint.fractured) {
        continue;
      }

      final node = Offset(
        weakPoint.position.dx * size.width,
        weakPoint.position.dy * size.height,
      );
      if ((tap - node).distance <= hitRadius) {
        return index;
      }
    }

    return null;
  }

  List<_ParticleRay> _createParticleRays() {
    final random = math.Random();
    return List.generate(18, (index) {
      final angle = (math.pi * 2 / 18) * index + random.nextDouble() * 0.24;
      return _ParticleRay(
        angle: angle,
        distance: 34 + random.nextDouble() * 54,
        length: 12 + random.nextDouble() * 24,
        width: 1.1 + random.nextDouble() * 1.6,
        gold: index.isEven,
      );
    }, growable: false);
  }

  Future<void> _triggerClimax() async {
    if (_shattered) {
      return;
    }

    setState(() {
      _shattered = true;
      _shakeVersion++;
    });
    await HapticFeedback.vibrate();
    widget.onShatterFlash?.call();
    await Future<void>.delayed(const Duration(milliseconds: 520));

    if (!mounted) {
      return;
    }

    setState(() => _rewardRevealed = true);
    widget.onCompleted?.call();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.biggest.shortestSide;
        final size = Size.square(side);

        Widget crystal =
            AnimatedBuilder(
                  animation: _reflectionController,
                  builder: (context, child) {
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateX(0.18)
                        ..rotateY(-0.24),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ShaderMask(
                            blendMode: BlendMode.srcATop,
                            shaderCallback: (bounds) {
                              return SweepGradient(
                                center: Alignment.center,
                                transform: GradientRotation(
                                  _reflectionController.value * math.pi * 2,
                                ),
                                colors: const [
                                  Color(0xFF2563EB),
                                  Color(0xFF8B5CF6),
                                  Color(0xFFFFFFFF),
                                  Color(0xFF2563EB),
                                ],
                                stops: const [0, 0.42, 0.58, 1],
                              ).createShader(bounds);
                            },
                            child: CustomPaint(
                              size: size,
                              painter: _CrystalBodyPainter(
                                fracturedFaces: _fracturedFaces,
                                shattered: _shattered,
                              ),
                            ),
                          ),
                          CustomPaint(
                            size: size,
                            painter: _CrystalDetailPainter(
                              weakPoints: _weakPoints,
                              rewardRevealed: _rewardRevealed,
                            ),
                          ),
                          if (_rewardRevealed)
                            const Center(child: _RewardCoreVisual())
                                .animate()
                                .fadeIn(
                                  duration: 380.ms,
                                  curve: Curves.easeOutCubic,
                                )
                                .scale(
                                  begin: const Offset(0.72, 0.72),
                                  end: const Offset(1, 1),
                                  duration: 520.ms,
                                  curve: Curves.easeOutBack,
                                ),
                        ],
                      ),
                    );
                  },
                )
                .animate(
                  onPlay: (controller) {
                    controller.repeat(reverse: true);
                  },
                )
                .moveY(
                  begin: -9,
                  end: 9,
                  duration: 4000.ms,
                  curve: Curves.easeInOutSine,
                )
                .scale(
                  begin: const Offset(0.992, 0.992),
                  end: const Offset(1.012, 1.012),
                  duration: 4000.ms,
                  curve: Curves.easeInOutSine,
                );

        if (_shattered) {
          crystal = crystal
              .animate(key: ValueKey(_shakeVersion))
              .shake(
                hz: 18,
                offset: const Offset(8, 2),
                duration: 520.ms,
                curve: Curves.easeInOutCubic,
              )
              .scale(
                begin: const Offset(1, 1),
                end: const Offset(0.92, 0.92),
                duration: 520.ms,
                curve: Curves.easeOutCubic,
              );
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) => _handleTapDown(details, size),
          child: RepaintBoundary(
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedContainer(
                  duration: 320.ms,
                  width: side * (_rewardRevealed ? 0.58 : 0.82),
                  height: side * (_rewardRevealed ? 0.58 : 0.82),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF8B5CF6).withValues(alpha: 0.22),
                        const Color(0xFF2563EB).withValues(alpha: 0.14),
                        Colors.transparent,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color:
                            (_rewardRevealed
                                    ? VaultXColors.premiumGold
                                    : const Color(0xFF8B5CF6))
                                .withValues(alpha: 0.26),
                        blurRadius: _rewardRevealed ? 72 : 48,
                        spreadRadius: _rewardRevealed ? 8 : 2,
                      ),
                    ],
                  ),
                ),
                crystal,
                AnimatedBuilder(
                  animation: _particleController,
                  builder: (context, child) {
                    return CustomPaint(
                      size: size,
                      painter: _ParticleBurstPainter(
                        origin: _particleOrigin,
                        progress: _particleController.value,
                        rays: _particleRays,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Set<int> get _fracturedFaces {
    return {
      for (final point in _weakPoints)
        if (point.fractured) point.faceIndex,
    };
  }
}

class _RewardCoreVisual extends StatelessWidget {
  const _RewardCoreVisual();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(142, 142),
      painter: _RewardCorePainter(),
    );
  }
}

class _CrystalBodyPainter extends CustomPainter {
  const _CrystalBodyPainter({
    required this.fracturedFaces,
    required this.shattered,
  });

  final Set<int> fracturedFaces;
  final bool shattered;

  @override
  void paint(Canvas canvas, Size size) {
    final faces = _crystalFaces(size);
    final center = Offset(size.width / 2, size.height / 2);

    final aura = Paint()
      ..color = const Color(
        0xFF2563EB,
      ).withValues(alpha: shattered ? 0.1 : 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 32);
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: size.width * 0.68,
        height: size.height * 0.82,
      ),
      aura,
    );

    for (var index = 0; index < faces.length; index++) {
      final face = faces[index];
      final fractured = fracturedFaces.contains(index);
      final alpha = shattered
          ? 0.08
          : fractured
          ? 0.22
          : 0.82;

      canvas.drawPath(
        face.path,
        Paint()
          ..shader = ui.Gradient.linear(
            face.path.getBounds().topLeft,
            face.path.getBounds().bottomRight,
            [
              Colors.white.withValues(alpha: 0.28 * alpha),
              face.color.withValues(alpha: alpha),
              VaultXColors.deepNavy.withValues(alpha: 0.52 * alpha),
            ],
            [0, 0.42, 1],
          ),
      );
    }

    final outline = Path()
      ..moveTo(size.width * 0.5, size.height * 0.04)
      ..lineTo(size.width * 0.82, size.height * 0.27)
      ..lineTo(size.width * 0.76, size.height * 0.73)
      ..lineTo(size.width * 0.5, size.height * 0.96)
      ..lineTo(size.width * 0.22, size.height * 0.73)
      ..lineTo(size.width * 0.18, size.height * 0.28)
      ..close();

    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..shader = ui.Gradient.linear(
          Offset(size.width * 0.5, 0),
          Offset(size.width * 0.5, size.height),
          [
            Colors.white.withValues(alpha: shattered ? 0.18 : 0.72),
            const Color(0xFF8B5CF6).withValues(alpha: 0.38),
            const Color(0xFF2563EB).withValues(alpha: 0.58),
          ],
          [0, 0.48, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _CrystalBodyPainter oldDelegate) {
    return fracturedFaces != oldDelegate.fracturedFaces ||
        shattered != oldDelegate.shattered;
  }
}

class _CrystalDetailPainter extends CustomPainter {
  const _CrystalDetailPainter({
    required this.weakPoints,
    required this.rewardRevealed,
  });

  final List<_WeakPoint> weakPoints;
  final bool rewardRevealed;

  @override
  void paint(Canvas canvas, Size size) {
    if (!rewardRevealed) {
      _drawFacetLines(canvas, size);
    }

    for (final weakPoint in weakPoints) {
      final point = Offset(
        weakPoint.position.dx * size.width,
        weakPoint.position.dy * size.height,
      );

      if (weakPoint.fractured) {
        _drawCrack(canvas, size, point);
        continue;
      }

      _drawWeakPoint(canvas, size, point);
    }

    if (rewardRevealed) {
      _drawShards(canvas, size);
    }
  }

  void _drawFacetLines(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.48);
    final points = [
      Offset(size.width * 0.5, size.height * 0.04),
      Offset(size.width * 0.82, size.height * 0.27),
      Offset(size.width * 0.76, size.height * 0.73),
      Offset(size.width * 0.5, size.height * 0.96),
      Offset(size.width * 0.22, size.height * 0.73),
      Offset(size.width * 0.18, size.height * 0.28),
    ];

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white.withValues(alpha: 0.16);

    for (final point in points) {
      canvas.drawLine(center, point, paint);
    }
  }

  void _drawWeakPoint(Canvas canvas, Size size, Offset point) {
    final radius = size.shortestSide * 0.018;

    canvas.drawCircle(
      point,
      radius * 3,
      Paint()
        ..color = VaultXColors.premiumGold.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawCircle(
      point,
      radius * 1.45,
      Paint()
        ..shader = ui.Gradient.radial(
          point,
          radius * 1.45,
          [
            Colors.white.withValues(alpha: 0.94),
            VaultXColors.paleGold.withValues(alpha: 0.86),
            VaultXColors.premiumGold.withValues(alpha: 0.28),
          ],
          [0, 0.48, 1],
        ),
    );
    canvas.drawCircle(
      point,
      radius * 2.3,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = VaultXColors.premiumGold.withValues(alpha: 0.48),
    );
  }

  void _drawCrack(Canvas canvas, Size size, Offset origin) {
    final crackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.82);
    final goldPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round
      ..color = VaultXColors.paleGold.withValues(alpha: 0.42);

    final scale = size.shortestSide;
    final crack = Path()
      ..moveTo(origin.dx, origin.dy)
      ..lineTo(origin.dx + scale * 0.034, origin.dy - scale * 0.046)
      ..lineTo(origin.dx + scale * 0.078, origin.dy - scale * 0.024)
      ..moveTo(origin.dx, origin.dy)
      ..lineTo(origin.dx - scale * 0.036, origin.dy + scale * 0.04)
      ..lineTo(origin.dx - scale * 0.078, origin.dy + scale * 0.018)
      ..moveTo(origin.dx, origin.dy)
      ..lineTo(origin.dx + scale * 0.01, origin.dy + scale * 0.086);
    canvas.drawPath(crack, goldPaint);
    canvas.drawPath(crack, crackPaint);
  }

  void _drawShards(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final shardPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.28);

    for (var index = 0; index < 14; index++) {
      final angle = index * math.pi * 2 / 14;
      final start =
          center +
          Offset(math.cos(angle), math.sin(angle)) * size.shortestSide * 0.17;
      final end =
          center +
          Offset(math.cos(angle), math.sin(angle)) * size.shortestSide * 0.42;
      canvas.drawLine(start, end, shardPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CrystalDetailPainter oldDelegate) {
    return true;
  }
}

class _ParticleBurstPainter extends CustomPainter {
  const _ParticleBurstPainter({
    required this.origin,
    required this.progress,
    required this.rays,
  });

  final Offset origin;
  final double progress;
  final List<_ParticleRay> rays;

  @override
  void paint(Canvas canvas, Size size) {
    if (rays.isEmpty || progress <= 0 || progress >= 1) {
      return;
    }

    final opacity = (1 - progress).clamp(0.0, 1.0).toDouble();
    for (final ray in rays) {
      final direction = Offset(math.cos(ray.angle), math.sin(ray.angle));
      final travel = ray.distance * Curves.easeOutCubic.transform(progress);
      final start = origin + direction * (travel * 0.44);
      final end = origin + direction * (travel + ray.length);

      canvas.drawLine(
        start,
        end,
        Paint()
          ..strokeWidth = ray.width
          ..strokeCap = StrokeCap.round
          ..color = (ray.gold ? VaultXColors.paleGold : Colors.white)
              .withValues(alpha: opacity * 0.92),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ParticleBurstPainter oldDelegate) {
    return progress != oldDelegate.progress ||
        origin != oldDelegate.origin ||
        rays != oldDelegate.rays;
  }
}

class _RewardCorePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.32;

    canvas.drawCircle(
      center,
      radius * 1.35,
      Paint()
        ..color = VaultXColors.premiumGold.withValues(alpha: 0.24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          [
            Colors.white.withValues(alpha: 0.98),
            VaultXColors.paleGold.withValues(alpha: 0.92),
            VaultXColors.premiumGold.withValues(alpha: 0.44),
          ],
          [0, 0.42, 1],
        ),
    );

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = ui.Gradient.sweep(
        center,
        [
          Colors.white.withValues(alpha: 0.12),
          VaultXColors.premiumGold.withValues(alpha: 0.86),
          Colors.white.withValues(alpha: 0.12),
        ],
        [0, 0.52, 1],
      );
    canvas.drawCircle(center, radius * 1.28, ringPaint);

    final flarePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: 0.62);
    canvas.drawLine(
      Offset(center.dx - radius * 0.72, center.dy),
      Offset(center.dx + radius * 0.72, center.dy),
      flarePaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius * 0.72),
      Offset(center.dx, center.dy + radius * 0.72),
      flarePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

List<_CrystalFace> _crystalFaces(Size size) {
  final top = Offset(size.width * 0.5, size.height * 0.04);
  final upperLeft = Offset(size.width * 0.18, size.height * 0.28);
  final upperRight = Offset(size.width * 0.82, size.height * 0.27);
  final lowerLeft = Offset(size.width * 0.22, size.height * 0.73);
  final lowerRight = Offset(size.width * 0.76, size.height * 0.73);
  final bottom = Offset(size.width * 0.5, size.height * 0.96);
  final center = Offset(size.width * 0.5, size.height * 0.48);

  return [
    _CrystalFace(
      color: const Color(0xFF2563EB),
      path: Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(upperLeft.dx, upperLeft.dy)
        ..lineTo(center.dx, center.dy)
        ..lineTo(upperRight.dx, upperRight.dy)
        ..close(),
    ),
    _CrystalFace(
      color: const Color(0xFF1E3A8A),
      path: Path()
        ..moveTo(upperLeft.dx, upperLeft.dy)
        ..lineTo(lowerLeft.dx, lowerLeft.dy)
        ..lineTo(bottom.dx, bottom.dy)
        ..lineTo(center.dx, center.dy)
        ..close(),
    ),
    _CrystalFace(
      color: const Color(0xFF8B5CF6),
      path: Path()
        ..moveTo(upperRight.dx, upperRight.dy)
        ..lineTo(lowerRight.dx, lowerRight.dy)
        ..lineTo(bottom.dx, bottom.dy)
        ..lineTo(center.dx, center.dy)
        ..close(),
    ),
    _CrystalFace(
      color: const Color(0xFF2563EB),
      path: Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(bottom.dx, bottom.dy)
        ..lineTo(lowerLeft.dx, lowerLeft.dy)
        ..lineTo(upperLeft.dx, upperLeft.dy)
        ..close(),
    ),
  ];
}

class _WeakPoint {
  _WeakPoint({required this.position, required this.faceIndex});

  final Offset position;
  final int faceIndex;
  bool fractured = false;
}

class _NodeAnchor {
  const _NodeAnchor({
    required this.min,
    required this.max,
    required this.faceIndex,
  });

  final Offset min;
  final Offset max;
  final int faceIndex;
}

class _ParticleRay {
  const _ParticleRay({
    required this.angle,
    required this.distance,
    required this.length,
    required this.width,
    required this.gold,
  });

  final double angle;
  final double distance;
  final double length;
  final double width;
  final bool gold;
}

class _CrystalFace {
  const _CrystalFace({required this.path, required this.color});

  final Path path;
  final Color color;
}
