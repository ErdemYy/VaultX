import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_theme.dart';

class MissionCyberCard extends StatefulWidget {
  const MissionCyberCard({
    required this.title,
    required this.command,
    required this.reward,
    required this.current,
    required this.target,
    required this.onClaimed,
    super.key,
  });

  final String title;
  final String command;
  final String reward;
  final int current;
  final int target;
  final VoidCallback onClaimed;

  @override
  State<MissionCyberCard> createState() => _MissionCyberCardState();
}

class _MissionCyberCardState extends State<MissionCyberCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _particleController;
  var _claiming = false;

  double get _progress {
    if (widget.target == 0) {
      return 0;
    }

    return (widget.current / widget.target).clamp(0.0, 1.0);
  }

  bool get _complete => _progress >= 1;

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 720),
    );
  }

  @override
  void dispose() {
    _particleController.dispose();
    super.dispose();
  }

  Future<void> _claim() async {
    if (!_complete || _claiming) {
      return;
    }

    HapticFeedback.heavyImpact();
    setState(() => _claiming = true);
    _particleController.forward(from: 0);
    await Future<void>.delayed(const Duration(milliseconds: 650));

    if (mounted) {
      widget.onClaimed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return RepaintBoundary(
      child: AnimatedOpacity(
        opacity: _claiming ? 0 : 1,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInOutCubic,
        child: AnimatedScale(
          scale: _claiming ? 0.92 : 1,
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeInOutCubic,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: CustomPaint(
                foregroundPainter: _CyberBorderPainter(complete: _complete),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: const Color(0xFF0A0D16).withValues(alpha: 0.58),
                    boxShadow: _complete
                        ? [
                            BoxShadow(
                              color: VaultXColors.premiumGold.withValues(
                                alpha: 0.18,
                              ),
                              blurRadius: 30,
                              spreadRadius: 1,
                            ),
                            BoxShadow(
                              color: const Color(
                                0xFF10B981,
                              ).withValues(alpha: 0.1),
                              blurRadius: 18,
                              spreadRadius: -4,
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: VaultXColors.deepNavy.withValues(
                                alpha: 0.12,
                              ),
                              blurRadius: 24,
                              spreadRadius: -6,
                            ),
                          ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _MissionGlyph(complete: _complete),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleMedium?.copyWith(
                                      color: VaultXColors.porcelain,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.command,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: VaultXColors.porcelain.withValues(
                                        alpha: 0.58,
                                      ),
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            if (_complete)
                              const SizedBox.square(
                                dimension: 34,
                                child: AnimatedCheckmark(),
                              )
                            else
                              _MissionCode(progress: _progress),
                          ],
                        ),
                        const SizedBox(height: 18),
                        NeonProgressTube(progress: _progress),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(child: _RewardBadge(label: widget.reward)),
                            const SizedBox(width: 12),
                            if (_complete)
                              _ClaimReactorButton(
                                onTap: _claim,
                                particleAnimation: _particleController,
                              )
                            else
                              Text(
                                '${widget.current}/${widget.target}',
                                style: textTheme.labelLarge?.copyWith(
                                  color: VaultXColors.porcelain.withValues(
                                    alpha: 0.58,
                                  ),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NeonProgressTube extends StatelessWidget {
  const NeonProgressTube({required this.progress, super.key});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final target = progress.clamp(0.0, 1.0);

    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: target),
        duration: 1.seconds,
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          return CustomPaint(
            painter: _NeonTubePainter(progress: value),
            child: const SizedBox(height: 18),
          );
        },
      ),
    );
  }
}

class AnimatedCheckmark extends StatefulWidget {
  const AnimatedCheckmark({super.key});

  @override
  State<AnimatedCheckmark> createState() => _AnimatedCheckmarkState();
}

class _AnimatedCheckmarkState extends State<AnimatedCheckmark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _CheckPainter(progress: _controller.value),
          );
        },
      ),
    );
  }
}

class _ClaimReactorButton extends StatelessWidget {
  const _ClaimReactorButton({
    required this.onTap,
    required this.particleAnimation,
  });

  final VoidCallback onTap;
  final Animation<double> particleAnimation;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 112,
          height: 46,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            VaultXColors.paleGold.withValues(alpha: 0.98),
                            VaultXColors.premiumGold,
                            const Color(0xFFAA7C11),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: VaultXColors.premiumGold.withValues(
                              alpha: 0.5,
                            ),
                            blurRadius: 22,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  )
                  .animate(
                    onPlay: (controller) => controller.repeat(reverse: true),
                  )
                  .scaleXY(
                    begin: 0.985,
                    end: 1.035,
                    duration: 1300.ms,
                    curve: Curves.easeInOutSine,
                  ),
              Positioned.fill(
                child: Center(
                  child: Text(
                    'Claim',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: const Color(0xFF08101D),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: particleAnimation,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: _ClaimParticlePainter(
                          progress: particleAnimation.value,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissionGlyph extends StatelessWidget {
  const _MissionGlyph({required this.complete});

  final bool complete;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MissionGlyphPainter(complete: complete),
      child: const SizedBox.square(dimension: 44),
    );
  }
}

class _MissionCode extends StatelessWidget {
  const _MissionCode({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.black.withValues(alpha: 0.2),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        child: Text(
          '${(progress * 100).round()}%',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: VaultXColors.crystalBlue.withValues(alpha: 0.88),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _RewardBadge extends StatelessWidget {
  const _RewardBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: VaultXColors.premiumGold.withValues(alpha: 0.08),
          border: Border.all(
            color: VaultXColors.premiumGold.withValues(alpha: 0.28),
          ),
          boxShadow: [
            BoxShadow(
              color: VaultXColors.premiumGold.withValues(alpha: 0.14),
              blurRadius: 18,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: VaultXColors.paleGold,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _CyberBorderPainter extends CustomPainter {
  const _CyberBorderPainter({required this.complete});

  final bool complete;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = BorderRadius.circular(8).toRRect(rect.deflate(0.5));

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = complete ? 1.25 : 0.9
      ..shader = ui.Gradient.linear(
        rect.topLeft,
        rect.bottomRight,
        [
          Colors.white.withValues(alpha: 0.12),
          VaultXColors.deepNavy.withValues(alpha: 0.1),
          complete
              ? VaultXColors.premiumGold.withValues(alpha: 0.42)
              : Colors.white.withValues(alpha: 0.04),
        ],
        [0, 0.48, 1],
      );

    canvas.drawRRect(radius, borderPaint);

    if (complete) {
      canvas.drawRRect(
        radius.inflate(1.4),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = VaultXColors.premiumGold.withValues(alpha: 0.13)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CyberBorderPainter oldDelegate) {
    return complete != oldDelegate.complete;
  }
}

class _NeonTubePainter extends CustomPainter {
  const _NeonTubePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect =
        Offset(0, size.height * 0.2) & Size(size.width, size.height * 0.6);
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(rect.height / 2),
    );
    final complete = progress >= 0.995;
    final activeColor = complete
        ? const Color(0xFF10B981)
        : const Color(0xFF2563EB);

    canvas.drawRRect(
      rrect,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.045)
        ..style = PaintingStyle.fill,
    );

    final segmentCount = 18;
    final segmentGap = 3.5;
    final segmentWidth =
        (size.width - segmentGap * (segmentCount - 1)) / segmentCount;

    for (var i = 0; i < segmentCount; i++) {
      final left = i * (segmentWidth + segmentGap);
      final segmentRect = Rect.fromLTWH(
        left,
        rect.top,
        segmentWidth,
        rect.height,
      );
      final active = left + segmentWidth <= size.width * progress;
      canvas.drawRRect(
        RRect.fromRectAndRadius(segmentRect, Radius.circular(rect.height / 2)),
        Paint()
          ..shader = active
              ? ui.Gradient.linear(
                  segmentRect.centerLeft,
                  segmentRect.centerRight,
                  [
                    activeColor.withValues(alpha: 0.62),
                    complete
                        ? const Color(0xFF6EE7B7).withValues(alpha: 0.96)
                        : const Color(0xFF79B7FF).withValues(alpha: 0.92),
                  ],
                )
              : null
          ..color = active
              ? activeColor
              : Colors.white.withValues(alpha: 0.055),
      );
    }

    final activeRect = Rect.fromLTWH(
      0,
      rect.top,
      size.width * progress,
      rect.height,
    );
    if (activeRect.width > 2) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(activeRect, Radius.circular(rect.height / 2)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..color = activeColor.withValues(alpha: complete ? 0.44 : 0.32)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );

      canvas.drawCircle(
        Offset(activeRect.right.clamp(4.0, size.width - 4), rect.center.dy),
        3.5,
        Paint()
          ..color = activeColor.withValues(alpha: 0.92)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NeonTubePainter oldDelegate) {
    return progress != oldDelegate.progress;
  }
}

class _CheckPainter extends CustomPainter {
  const _CheckPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.22, size.height * 0.55)
      ..lineTo(size.width * 0.43, size.height * 0.72)
      ..lineTo(size.width * 0.8, size.height * 0.28);

    final metric = path.computeMetrics().first;
    final visible = metric.extractPath(
      0,
      metric.length * progress.clamp(0.0, 1.0),
    );

    canvas.drawPath(
      visible,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 4.8
        ..color = const Color(0xFF10B981).withValues(alpha: 0.42)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );

    canvas.drawPath(
      visible,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2.4
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(size.width, size.height),
          [const Color(0xFFECFDF5), const Color(0xFF10B981)],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _CheckPainter oldDelegate) {
    return progress != oldDelegate.progress;
  }
}

class _MissionGlyphPainter extends CustomPainter {
  const _MissionGlyphPainter({required this.complete});

  final bool complete;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final active = complete ? const Color(0xFF10B981) : const Color(0xFF2563EB);

    canvas.drawCircle(
      center,
      size.width * 0.43,
      Paint()
        ..shader = ui.Gradient.radial(center, size.width * 0.5, [
          active.withValues(alpha: 0.32),
          Colors.transparent,
        ]),
    );

    final diamond = Path()
      ..moveTo(center.dx, size.height * 0.12)
      ..lineTo(size.width * 0.86, center.dy)
      ..lineTo(center.dx, size.height * 0.88)
      ..lineTo(size.width * 0.14, center.dy)
      ..close();

    canvas.drawPath(
      diamond,
      Paint()
        ..shader =
            ui.Gradient.linear(Offset.zero, Offset(size.width, size.height), [
              active.withValues(alpha: 0.72),
              VaultXColors.deepSpace.withValues(alpha: 0.6),
            ]),
    );
    canvas.drawPath(
      diamond,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: 0.18),
    );

    canvas.drawCircle(
      center,
      4,
      Paint()..color = VaultXColors.porcelain.withValues(alpha: 0.78),
    );
  }

  @override
  bool shouldRepaint(covariant _MissionGlyphPainter oldDelegate) {
    return complete != oldDelegate.complete;
  }
}

class _ClaimParticlePainter extends CustomPainter {
  const _ClaimParticlePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) {
      return;
    }

    final center = Offset(size.width / 2, size.height / 2);
    final fade = 1 - progress;
    final maxDistance = size.width * 0.58;

    for (var i = 0; i < 22; i++) {
      final angle = (math.pi * 2 / 22) * i + 0.18;
      final distance = maxDistance * progress * (0.72 + (i % 5) * 0.07);
      final start =
          center + Offset(math.cos(angle), math.sin(angle)) * distance * 0.56;
      final end = center + Offset(math.cos(angle), math.sin(angle)) * distance;

      canvas.drawLine(
        start,
        end,
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.5 + (i % 3) * 0.4
          ..color = (i.isEven ? VaultXColors.paleGold : Colors.white)
              .withValues(alpha: 0.82 * fade),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ClaimParticlePainter oldDelegate) {
    return progress != oldDelegate.progress;
  }
}
