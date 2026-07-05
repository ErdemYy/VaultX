import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/navy_gradient_background.dart';

enum RewardRarity { common, rare, legendary }

class RewardRevealPayload {
  const RewardRevealPayload({
    this.amount = 150,
    this.label = 'Crystals',
    this.rarity = RewardRarity.legendary,
    this.artifactName = 'Solar Vault Shard',
  });

  final int amount;
  final String label;
  final RewardRarity rarity;
  final String artifactName;
}

class RewardRevealScreen extends StatefulWidget {
  const RewardRevealScreen({
    super.key,
    this.payload = const RewardRevealPayload(),
  });

  final RewardRevealPayload payload;

  @override
  State<RewardRevealScreen> createState() => _RewardRevealScreenState();
}

class _RewardRevealScreenState extends State<RewardRevealScreen>
    with TickerProviderStateMixin {
  late final AnimationController _flashController;
  late final AnimationController _particleController;
  late final AnimationController _artifactController;
  late final AnimationController _odometerController;
  late final List<_RewardRay> _rays;

  var _displayedAmount = 0;
  var _showActions = false;
  var _finalImpactSent = false;

  Color get _rarityColor => switch (widget.payload.rarity) {
    RewardRarity.common => const Color(0xFF2563EB),
    RewardRarity.rare => const Color(0xFF8B5CF6),
    RewardRarity.legendary => VaultXColors.premiumGold,
  };

  String get _rarityLabel => switch (widget.payload.rarity) {
    RewardRarity.common => 'COMMON',
    RewardRarity.rare => 'RARE',
    RewardRarity.legendary => 'LEGENDARY',
  };

  @override
  void initState() {
    super.initState();
    _rays = _createRewardRays();
    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 980),
    );
    _artifactController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();
    _odometerController =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 920),
          )
          ..addListener(_syncOdometer)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && !_finalImpactSent) {
              _finalImpactSent = true;
              setState(() => _displayedAmount = widget.payload.amount);
              HapticFeedback.heavyImpact();
            }
          });

    _startRevealChoreography();
  }

  @override
  void dispose() {
    _flashController.dispose();
    _particleController.dispose();
    _artifactController.dispose();
    _odometerController.dispose();
    super.dispose();
  }

  Future<void> _startRevealChoreography() async {
    _flashController.forward(from: 0);
    _particleController.forward(from: 0);
    await Future<void>.delayed(const Duration(milliseconds: 260));

    if (!mounted) {
      return;
    }

    _odometerController.forward(from: 0);
    await Future<void>.delayed(const Duration(milliseconds: 1240));

    if (!mounted) {
      return;
    }

    setState(() => _showActions = true);
  }

  void _syncOdometer() {
    final curve = Curves.easeOutCubic.transform(_odometerController.value);
    final next = (widget.payload.amount * curve).floor().clamp(
      0,
      widget.payload.amount,
    );

    if (next == _displayedAmount) {
      return;
    }

    setState(() => _displayedAmount = next);
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: NavyGradientBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const _BlurredRevealBackdrop(),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(22, 22, 22, 22 + bottomInset),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxHeight < 640;
                    final artifactSize =
                        (constraints.maxHeight * (compact ? 0.31 : 0.37))
                            .clamp(178.0, 286.0)
                            .toDouble();
                    final artifactInnerSize = artifactSize * 0.72;
                    final titleStyle = compact
                        ? Theme.of(context).textTheme.titleLarge
                        : Theme.of(context).textTheme.headlineSmall;

                    return Column(
                      children: [
                        const Spacer(),
                        Text(
                              _rarityLabel,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    color: _rarityColor,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 2.6,
                                  ),
                            )
                            .animate()
                            .fadeIn(delay: 320.ms, duration: 420.ms)
                            .moveY(begin: 12, end: 0, duration: 420.ms),
                        SizedBox(height: compact ? 10 : 18),
                        SizedBox.square(
                          dimension: artifactSize,
                          child: AnimatedBuilder(
                            animation: Listenable.merge([
                              _artifactController,
                              _particleController,
                            ]),
                            builder: (context, child) {
                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  _ArtifactAura(
                                    color: _rarityColor,
                                    size: artifactSize * 0.84,
                                  ),
                                  CustomPaint(
                                    size: Size.square(artifactSize),
                                    painter: _RewardParticleBurstPainter(
                                      rays: _rays,
                                      progress: _particleController.value,
                                      rarityColor: _rarityColor,
                                    ),
                                  ),
                                  Transform(
                                        alignment: Alignment.center,
                                        transform: Matrix4.identity()
                                          ..setEntry(3, 2, 0.001)
                                          ..rotateX(0.18)
                                          ..rotateY(
                                            math.sin(
                                                  _artifactController.value *
                                                      math.pi *
                                                      2,
                                                ) *
                                                0.42,
                                          ),
                                        child: CustomPaint(
                                          size: Size.square(artifactInnerSize),
                                          painter: _RewardArtifactPainter(
                                            rarityColor: _rarityColor,
                                            rotationValue:
                                                _artifactController.value,
                                          ),
                                        ),
                                      )
                                      .animate(
                                        onPlay: (controller) {
                                          controller.repeat(reverse: true);
                                        },
                                      )
                                      .scale(
                                        begin: const Offset(0.975, 0.975),
                                        end: const Offset(1.035, 1.035),
                                        duration: 2200.ms,
                                        curve: Curves.easeInOutSine,
                                      ),
                                ],
                              );
                            },
                          ),
                        ),
                        SizedBox(height: compact ? 14 : 22),
                        Text(
                              widget.payload.artifactName,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              style: titleStyle?.copyWith(
                                color: VaultXColors.porcelain,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                            .animate()
                            .fadeIn(delay: 520.ms, duration: 460.ms)
                            .moveY(begin: 14, end: 0, duration: 460.ms),
                        SizedBox(height: compact ? 8 : 14),
                        _OdometerRewardText(
                          amount: _displayedAmount,
                          label: widget.payload.label,
                          color: _rarityColor,
                          compact: compact,
                        ),
                        const Spacer(),
                        _RewardActions(
                          visible: _showActions,
                          rarityColor: _rarityColor,
                          compact: compact,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _flashController,
                builder: (context, child) {
                  final opacity =
                      1 - Curves.easeOutCubic.transform(_flashController.value);

                  return Opacity(
                    opacity: opacity.clamp(0, 1).toDouble(),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            Colors.white,
                            Colors.white.withValues(alpha: 0.82),
                            Colors.white.withValues(alpha: 0),
                          ],
                          stops: const [0, 0.18, 1],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<_RewardRay> _createRewardRays() {
    final random = math.Random(37);
    return List.generate(26, (index) {
      final angle = index * math.pi * 2 / 26 + random.nextDouble() * 0.12;
      return _RewardRay(
        angle: angle,
        distance: 78 + random.nextDouble() * 118,
        length: 18 + random.nextDouble() * 36,
        width: 1 + random.nextDouble() * 1.8,
        gold: index % 3 != 1,
      );
    }, growable: false);
  }
}

class _BlurredRevealBackdrop extends StatelessWidget {
  const _BlurredRevealBackdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: _GhostVaultPainter()),
        ClipRect(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 60, sigmaY: 60),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: VaultXColors.deepSpace.withValues(alpha: 0.6),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ArtifactAura extends StatelessWidget {
  const _ArtifactAura({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: 0.36),
            color.withValues(alpha: 0.13),
            Colors.transparent,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.36),
            blurRadius: 72,
            spreadRadius: 7,
          ),
        ],
      ),
    );
  }
}

class _OdometerRewardText extends StatelessWidget {
  const _OdometerRewardText({
    required this.amount,
    required this.label,
    required this.color,
    required this.compact,
  });

  final int amount;
  final String label;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final valueStyle = compact
        ? Theme.of(context).textTheme.headlineMedium
        : Theme.of(context).textTheme.displaySmall;

    return Column(
      children: [
        Text(
          '+$amount',
          style: valueStyle?.copyWith(
            color: VaultXColors.porcelain,
            fontWeight: FontWeight.w800,
            shadows: [
              Shadow(color: color.withValues(alpha: 0.62), blurRadius: 28),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: color.withValues(alpha: 0.86),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _RewardActions extends StatelessWidget {
  const _RewardActions({
    required this.visible,
    required this.rarityColor,
    required this.compact,
  });

  final bool visible;
  final Color rarityColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: 420.ms,
          curve: Curves.easeOutCubic,
          child: IgnorePointer(
            ignoring: !visible,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _RewardActionButton(
                  label: 'Add to Collection',
                  icon: Icons.collections_bookmark_rounded,
                  primary: true,
                  color: rarityColor,
                  compact: compact,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    context.go('/collection');
                  },
                ),
                SizedBox(height: compact ? 8 : 12),
                _RewardActionButton(
                  label: 'Dig Again',
                  icon: Icons.auto_awesome_rounded,
                  primary: false,
                  color: rarityColor,
                  compact: compact,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    context.go('/dig');
                  },
                ),
              ],
            ),
          ),
        )
        .animate(target: visible ? 1 : 0)
        .moveY(begin: 18, end: 0, duration: 420.ms, curve: Curves.easeOutCubic);
  }
}

class _RewardActionButton extends StatefulWidget {
  const _RewardActionButton({
    required this.label,
    required this.icon,
    required this.primary,
    required this.color,
    required this.compact,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool primary;
  final Color color;
  final bool compact;
  final VoidCallback onTap;

  @override
  State<_RewardActionButton> createState() => _RewardActionButtonState();
}

class _RewardActionButtonState extends State<_RewardActionButton> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(8);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: 110.ms,
        curve: Curves.easeOutCubic,
        child: ClipRRect(
          borderRadius: borderRadius,
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: widget.compact ? 50 : 58,
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                gradient: widget.primary
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          VaultXColors.deepNavy.withValues(alpha: 0.98),
                          widget.color.withValues(alpha: 0.74),
                          VaultXColors.deepSpace.withValues(alpha: 0.98),
                        ],
                      )
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.045),
                          Colors.white.withValues(alpha: 0.018),
                        ],
                      ),
                border: Border.all(
                  color: widget.primary
                      ? VaultXColors.premiumGold.withValues(alpha: 0.48)
                      : Colors.white.withValues(alpha: 0.12),
                  width: 0.9,
                ),
                boxShadow: widget.primary
                    ? [
                        BoxShadow(
                          color: widget.color.withValues(alpha: 0.32),
                          blurRadius: 26,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    widget.icon,
                    size: 20,
                    color: widget.primary
                        ? VaultXColors.porcelain
                        : VaultXColors.paleGold.withValues(alpha: 0.86),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    widget.label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: VaultXColors.porcelain,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RewardArtifactPainter extends CustomPainter {
  const _RewardArtifactPainter({
    required this.rarityColor,
    required this.rotationValue,
  });

  final Color rarityColor;
  final double rotationValue;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final width = size.width;
    final height = size.height;

    final top = Offset(width * 0.5, height * 0.03);
    final rightTop = Offset(width * 0.83, height * 0.25);
    final right = Offset(width * 0.76, height * 0.68);
    final bottom = Offset(width * 0.5, height * 0.95);
    final left = Offset(width * 0.24, height * 0.68);
    final leftTop = Offset(width * 0.17, height * 0.25);
    final mid = Offset(width * 0.5, height * 0.46);

    final glow = Paint()
      ..color = rarityColor.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26);
    canvas.drawOval(
      Rect.fromCenter(
        center: center,
        width: width * 0.74,
        height: height * 0.86,
      ),
      glow,
    );

    final faces = [
      _ArtifactFace(
        path: Path()
          ..moveTo(top.dx, top.dy)
          ..lineTo(leftTop.dx, leftTop.dy)
          ..lineTo(mid.dx, mid.dy)
          ..lineTo(rightTop.dx, rightTop.dy)
          ..close(),
        color: rarityColor,
        alpha: 0.7,
      ),
      _ArtifactFace(
        path: Path()
          ..moveTo(leftTop.dx, leftTop.dy)
          ..lineTo(left.dx, left.dy)
          ..lineTo(bottom.dx, bottom.dy)
          ..lineTo(mid.dx, mid.dy)
          ..close(),
        color: VaultXColors.deepNavy,
        alpha: 0.88,
      ),
      _ArtifactFace(
        path: Path()
          ..moveTo(rightTop.dx, rightTop.dy)
          ..lineTo(right.dx, right.dy)
          ..lineTo(bottom.dx, bottom.dy)
          ..lineTo(mid.dx, mid.dy)
          ..close(),
        color: rarityColor,
        alpha: 0.52,
      ),
    ];

    for (final face in faces) {
      final bounds = face.path.getBounds();
      canvas.drawPath(
        face.path,
        Paint()
          ..shader = ui.Gradient.linear(
            bounds.topLeft,
            bounds.bottomRight,
            [
              Colors.white.withValues(alpha: 0.22),
              face.color.withValues(alpha: face.alpha),
              VaultXColors.deepSpace.withValues(alpha: 0.86),
            ],
            [0, 0.45, 1],
          ),
      );
    }

    final outline = Path()
      ..moveTo(top.dx, top.dy)
      ..lineTo(rightTop.dx, rightTop.dy)
      ..lineTo(right.dx, right.dy)
      ..lineTo(bottom.dx, bottom.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(leftTop.dx, leftTop.dy)
      ..close();
    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..shader = ui.Gradient.linear(
          top,
          bottom,
          [
            Colors.white.withValues(alpha: 0.86),
            rarityColor.withValues(alpha: 0.72),
            VaultXColors.paleGold.withValues(alpha: 0.5),
          ],
          [0, 0.48, 1],
        ),
    );

    final ringRadius = width * 0.17;
    canvas.drawCircle(
      mid,
      ringRadius,
      Paint()
        ..shader = ui.Gradient.radial(
          mid,
          ringRadius,
          [
            Colors.white.withValues(alpha: 0.84),
            rarityColor.withValues(alpha: 0.58),
            VaultXColors.deepSpace.withValues(alpha: 0.2),
          ],
          [0, 0.54, 1],
        ),
    );

    final spokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round
      ..color = VaultXColors.deepSpace.withValues(alpha: 0.68);
    for (var index = 0; index < 8; index++) {
      final angle = index * math.pi * 2 / 8 + rotationValue * math.pi * 2;
      canvas.drawLine(
        mid,
        mid + Offset(math.cos(angle), math.sin(angle)) * ringRadius * 0.72,
        spokePaint,
      );
    }

    final facetPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05
      ..color = Colors.white.withValues(alpha: 0.18);
    for (final point in [top, rightTop, right, bottom, left, leftTop]) {
      canvas.drawLine(point, mid, facetPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RewardArtifactPainter oldDelegate) {
    return rarityColor != oldDelegate.rarityColor ||
        rotationValue != oldDelegate.rotationValue;
  }
}

class _RewardParticleBurstPainter extends CustomPainter {
  const _RewardParticleBurstPainter({
    required this.rays,
    required this.progress,
    required this.rarityColor,
  });

  final List<_RewardRay> rays;
  final double progress;
  final Color rarityColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress >= 1) {
      return;
    }

    final center = Offset(size.width / 2, size.height / 2);
    final eased = Curves.easeOutCubic.transform(progress);
    final opacity = (1 - progress).clamp(0.0, 1.0).toDouble();

    for (final ray in rays) {
      final direction = Offset(math.cos(ray.angle), math.sin(ray.angle));
      final start = center + direction * (ray.distance * eased * 0.28);
      final end = center + direction * (ray.distance * eased + ray.length);

      canvas.drawLine(
        start,
        end,
        Paint()
          ..strokeWidth = ray.width
          ..strokeCap = StrokeCap.round
          ..color = (ray.gold ? VaultXColors.paleGold : rarityColor).withValues(
            alpha: opacity * 0.92,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RewardParticleBurstPainter oldDelegate) {
    return progress != oldDelegate.progress ||
        rarityColor != oldDelegate.rarityColor ||
        rays != oldDelegate.rays;
  }
}

class _GhostVaultPainter extends CustomPainter {
  const _GhostVaultPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.46);
    final radius = size.shortestSide * 0.28;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 42
        ..color = VaultXColors.deepNavy.withValues(alpha: 0.16),
    );
    canvas.drawCircle(
      center,
      radius * 0.58,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 16
        ..color = VaultXColors.premiumGold.withValues(alpha: 0.08),
    );
    canvas.drawLine(
      Offset(center.dx - radius * 0.6, center.dy + radius * 0.78),
      Offset(center.dx + radius * 0.6, center.dy + radius * 0.78),
      Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.07),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RewardRay {
  const _RewardRay({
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

class _ArtifactFace {
  const _ArtifactFace({
    required this.path,
    required this.color,
    required this.alpha,
  });

  final Path path;
  final Color color;
  final double alpha;
}
