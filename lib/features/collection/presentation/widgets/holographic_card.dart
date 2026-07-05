import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';

enum HolographicCardRarity { common, rare, legendary }

class HolographicCard extends StatefulWidget {
  const HolographicCard({
    required this.title,
    required this.subtitle,
    required this.rarity,
    required this.unlocked,
    super.key,
  });

  final String title;
  final String subtitle;
  final HolographicCardRarity rarity;
  final bool unlocked;

  @override
  State<HolographicCard> createState() => _HolographicCardState();
}

class _HolographicCardState extends State<HolographicCard>
    with SingleTickerProviderStateMixin {
  static const _maxTiltRadians = math.pi / 9;

  late final AnimationController _resetController;
  Animation<double>? _pitchReset;
  Animation<double>? _yawReset;

  double _pitch = 0;
  double _yaw = 0;
  var _edgeHapticArmed = true;
  var _verticalScrollIntent = false;
  Offset _dragDelta = Offset.zero;

  Color get _rarityColor => switch (widget.rarity) {
    HolographicCardRarity.common => const Color(0xFF2563EB),
    HolographicCardRarity.rare => const Color(0xFF8B5CF6),
    HolographicCardRarity.legendary => VaultXColors.premiumGold,
  };

  String get _rarityLabel => switch (widget.rarity) {
    HolographicCardRarity.common => 'COMMON',
    HolographicCardRarity.rare => 'RARE',
    HolographicCardRarity.legendary => 'LEGENDARY',
  };

  @override
  void initState() {
    super.initState();
    _resetController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 620),
        )..addListener(() {
          final pitchReset = _pitchReset;
          final yawReset = _yawReset;
          if (pitchReset == null || yawReset == null) {
            return;
          }

          setState(() {
            _pitch = pitchReset.value;
            _yaw = yawReset.value;
          });
        });
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _handlePanDown(DragDownDetails details) {
    if (!widget.unlocked) {
      return;
    }

    _resetController.stop();
    _verticalScrollIntent = false;
    _dragDelta = Offset.zero;
    _edgeHapticArmed = true;
    HapticFeedback.lightImpact();
  }

  void _handlePanUpdate(DragUpdateDetails details, Size size) {
    if (!widget.unlocked || _verticalScrollIntent) {
      return;
    }

    _dragDelta += details.delta;
    if (_dragDelta.dy.abs() > 12 &&
        _dragDelta.dy.abs() > _dragDelta.dx.abs() * 1.45) {
      _verticalScrollIntent = true;
      _springBack();
      return;
    }

    final local = details.localPosition;
    final normalizedX = ((local.dx / size.width) - 0.5) * 2;
    final normalizedY = ((local.dy / size.height) - 0.5) * 2;
    final nextYaw = (normalizedX * _maxTiltRadians).clamp(
      -_maxTiltRadians,
      _maxTiltRadians,
    );
    final nextPitch = (-normalizedY * _maxTiltRadians).clamp(
      -_maxTiltRadians,
      _maxTiltRadians,
    );

    final nearEdge =
        nextYaw.abs() > _maxTiltRadians * 0.94 ||
        nextPitch.abs() > _maxTiltRadians * 0.94;
    if (nearEdge && _edgeHapticArmed) {
      _edgeHapticArmed = false;
      HapticFeedback.lightImpact();
    } else if (!nearEdge) {
      _edgeHapticArmed = true;
    }

    setState(() {
      _yaw = nextYaw.toDouble();
      _pitch = nextPitch.toDouble();
    });
  }

  void _handlePanEnd(DragEndDetails details) {
    if (!widget.unlocked) {
      return;
    }

    _springBack();
  }

  void _springBack() {
    _pitchReset = Tween<double>(begin: _pitch, end: 0).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.elasticOut),
    );
    _yawReset = Tween<double>(begin: _yaw, end: 0).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.elasticOut),
    );
    _resetController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 0.72,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final glareBegin = Alignment(
            (-1 - _yaw * 2.6).clamp(-1.0, 1.0),
            (-1 + _pitch * 2.6).clamp(-1.0, 1.0),
          );
          final glareEnd = Alignment(
            (1 - _yaw * 2.6).clamp(-1.0, 1.0),
            (1 + _pitch * 2.6).clamp(-1.0, 1.0),
          );

          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            dragStartBehavior: DragStartBehavior.down,
            onPanDown: widget.unlocked ? _handlePanDown : null,
            onPanUpdate: widget.unlocked
                ? (details) => _handlePanUpdate(details, size)
                : null,
            onPanEnd: widget.unlocked ? _handlePanEnd : null,
            onPanCancel: widget.unlocked ? _springBack : null,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateX(_pitch)
                ..rotateY(_yaw),
              child: RepaintBoundary(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOutCubic,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: widget.unlocked
                        ? [
                            BoxShadow(
                              color: _rarityColor.withValues(alpha: 0.22),
                              blurRadius: 28,
                              spreadRadius: 1.2,
                            ),
                          ]
                        : null,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              gradient: widget.unlocked
                                  ? LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        VaultXColors.deepNavy.withValues(
                                          alpha: 0.74,
                                        ),
                                        VaultXColors.deepSpace.withValues(
                                          alpha: 0.92,
                                        ),
                                        _rarityColor.withValues(alpha: 0.18),
                                      ],
                                    )
                                  : LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.black.withValues(alpha: 0.3),
                                        VaultXColors.voidBlack.withValues(
                                          alpha: 0.82,
                                        ),
                                      ],
                                    ),
                              border: Border.all(
                                color: widget.unlocked
                                    ? _rarityColor.withValues(alpha: 0.34)
                                    : Colors.white.withValues(alpha: 0.06),
                                width: 0.9,
                              ),
                            ),
                          ),
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _CardConstellationPainter(
                                color: _rarityColor,
                                unlocked: widget.unlocked,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _RarityBadge(
                                  label: widget.unlocked
                                      ? _rarityLabel
                                      : 'LOCKED',
                                  color: _rarityColor,
                                  unlocked: widget.unlocked,
                                ),
                                const Spacer(),
                                Expanded(
                                  flex: 7,
                                  child: Center(
                                    child: CustomPaint(
                                      painter: _ArtifactSilhouettePainter(
                                        color: _rarityColor,
                                        unlocked: widget.unlocked,
                                      ),
                                      size: Size(
                                        size.width * 0.52,
                                        size.height * 0.38,
                                      ),
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  widget.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(
                                        color: widget.unlocked
                                            ? VaultXColors.porcelain
                                            : VaultXColors.porcelain.withValues(
                                                alpha: 0.42,
                                              ),
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: widget.unlocked
                                            ? VaultXColors.paleGold.withValues(
                                                alpha: 0.7,
                                              )
                                            : VaultXColors.porcelain.withValues(
                                                alpha: 0.3,
                                              ),
                                      ),
                                ),
                              ],
                            ),
                          ),
                          if (widget.unlocked)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: glareBegin,
                                      end: glareEnd,
                                      colors: [
                                        VaultXColors.premiumGold.withValues(
                                          alpha: 0.06,
                                        ),
                                        Colors.white.withValues(alpha: 0.26),
                                        const Color(
                                          0xFF2563EB,
                                        ).withValues(alpha: 0.1),
                                        Colors.transparent,
                                      ],
                                      stops: const [0, 0.38, 0.62, 1],
                                    ),
                                    backgroundBlendMode: BlendMode.overlay,
                                  ),
                                ),
                              ),
                            ),
                          if (!widget.unlocked)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.26),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RarityBadge extends StatelessWidget {
  const _RarityBadge({
    required this.label,
    required this.color,
    required this.unlocked,
  });

  final String label;
  final Color color;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: unlocked
              ? color.withValues(alpha: 0.14)
              : Colors.white.withValues(alpha: 0.035),
          border: Border.all(
            color: unlocked
                ? color.withValues(alpha: 0.34)
                : Colors.white.withValues(alpha: 0.06),
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: unlocked
                ? VaultXColors.porcelain
                : VaultXColors.porcelain.withValues(alpha: 0.38),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ArtifactSilhouettePainter extends CustomPainter {
  const _ArtifactSilhouettePainter({
    required this.color,
    required this.unlocked,
  });

  final Color color;
  final bool unlocked;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final center = Offset(width / 2, height / 2);
    final points = [
      Offset(width * 0.5, height * 0.02),
      Offset(width * 0.84, height * 0.24),
      Offset(width * 0.72, height * 0.76),
      Offset(width * 0.5, height * 0.98),
      Offset(width * 0.28, height * 0.76),
      Offset(width * 0.16, height * 0.24),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    path.close();

    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: width * 0.86,
        height: height * 0.96,
      ),
      Paint()
        ..color = (unlocked ? color : Colors.black).withValues(
          alpha: unlocked ? 0.24 : 0.26,
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    canvas.drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(
          points.first,
          points[3],
          unlocked
              ? [
                  Colors.white.withValues(alpha: 0.4),
                  color.withValues(alpha: 0.82),
                  VaultXColors.deepNavy.withValues(alpha: 0.72),
                ]
              : [
                  Colors.grey.shade700.withValues(alpha: 0.36),
                  Colors.grey.shade900.withValues(alpha: 0.5),
                  Colors.black.withValues(alpha: 0.68),
                ],
          [0, 0.48, 1],
        ),
    );

    final facetPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = (unlocked ? Colors.white : Colors.grey).withValues(
        alpha: unlocked ? 0.26 : 0.16,
      );
    for (final point in points) {
      canvas.drawLine(center, point, facetPaint);
    }

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = (unlocked ? VaultXColors.paleGold : Colors.grey).withValues(
          alpha: unlocked ? 0.52 : 0.22,
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _ArtifactSilhouettePainter oldDelegate) {
    return color != oldDelegate.color || unlocked != oldDelegate.unlocked;
  }
}

class _CardConstellationPainter extends CustomPainter {
  const _CardConstellationPainter({
    required this.color,
    required this.unlocked,
  });

  final Color color;
  final bool unlocked;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = (unlocked ? color : Colors.grey).withValues(
        alpha: unlocked ? 0.14 : 0.06,
      );
    final dotPaint = Paint()
      ..color = (unlocked ? VaultXColors.paleGold : Colors.grey).withValues(
        alpha: unlocked ? 0.22 : 0.08,
      );

    final points = [
      Offset(size.width * 0.18, size.height * 0.16),
      Offset(size.width * 0.78, size.height * 0.12),
      Offset(size.width * 0.86, size.height * 0.44),
      Offset(size.width * 0.22, size.height * 0.82),
      Offset(size.width * 0.72, size.height * 0.9),
    ];

    for (var i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], linePaint);
    }
    for (final point in points) {
      canvas.drawCircle(point, 1.6, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CardConstellationPainter oldDelegate) {
    return color != oldDelegate.color || unlocked != oldDelegate.unlocked;
  }
}
