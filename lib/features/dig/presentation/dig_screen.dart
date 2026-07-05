import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../reward/presentation/reward_reveal_screen.dart';
import '../../../shared/widgets/navy_gradient_background.dart';
import 'widgets/crystal_core.dart';

class DigScreen extends StatefulWidget {
  const DigScreen({super.key});

  @override
  State<DigScreen> createState() => _DigScreenState();
}

class _DigScreenState extends State<DigScreen> {
  static const _maxEnergy = 5;

  var _energy = _maxEnergy;
  var _coreRevealed = false;
  var _flashVersion = 0;

  void _spendEnergy() {
    setState(() {
      _energy = (_energy - 1).clamp(0, _maxEnergy);
    });
  }

  void _triggerFlash() {
    setState(() => _flashVersion++);
  }

  Future<void> _completeDig() async {
    setState(() => _coreRevealed = true);
    await Future<void>.delayed(const Duration(milliseconds: 640));

    if (!mounted) {
      return;
    }

    context.go(
      '/reward',
      extra: const RewardRevealPayload(
        amount: 150,
        label: 'Crystals',
        rarity: RewardRarity.legendary,
        artifactName: 'Solar Vault Shard',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: NavyGradientBackground(
        child: Stack(
          children: [
            SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 22 + bottomInset),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DigEnergyHud(energy: _energy, maxEnergy: _maxEnergy),
                    const SizedBox(height: 24),
                    _DigHeader(coreRevealed: _coreRevealed),
                    Expanded(
                      child: Center(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final crystalSize = constraints.biggest.shortestSide
                                .clamp(300.0, 470.0)
                                .toDouble();

                            return SizedBox.square(
                              dimension: crystalSize,
                              child: CrystalCore(
                                onWeakPointFractured: _spendEnergy,
                                onShatterFlash: _triggerFlash,
                                onCompleted: _completeDig,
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
            _DigFlash(version: _flashVersion),
          ],
        ),
      ),
    );
  }
}

class _DigHeader extends StatelessWidget {
  const _DigHeader({required this.coreRevealed});

  final bool coreRevealed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dig Zone',
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: VaultXColors.porcelain,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          coreRevealed
              ? 'Reward core exposed. Extraction chamber is stabilizing.'
              : 'Fracture the golden weak points with precise strikes.',
          style: textTheme.bodyMedium?.copyWith(
            color: VaultXColors.porcelain.withValues(alpha: 0.62),
          ),
        ),
      ],
    );
  }
}

class DigEnergyHud extends StatelessWidget {
  const DigEnergyHud({
    required this.energy,
    required this.maxEnergy,
    super.key,
  });

  final int energy;
  final int maxEnergy;

  @override
  Widget build(BuildContext context) {
    final progress = maxEnergy == 0 ? 0.0 : energy / maxEnergy;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: CustomPaint(
          painter: _EnergyHudPainter(progress: progress),
          child: SizedBox(
            height: 76,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 12),
              child: Row(
                children: [
                  Icon(
                    Icons.radar_rounded,
                    color: Color.lerp(
                      const Color(0xFF2563EB),
                      const Color(0xFFF59E0B),
                      1 - progress,
                    ),
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Crystal Fracturer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: VaultXColors.porcelain,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Energy $energy/$maxEnergy',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: VaultXColors.porcelain.withValues(
                                  alpha: 0.58,
                                ),
                              ),
                        ),
                      ],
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

class _EnergyHudPainter extends CustomPainter {
  const _EnergyHudPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final warning = Color.lerp(
      const Color(0xFF1E3A8A),
      const Color(0xFFF59E0B),
      1 - progress,
    )!;

    final shellPath = Path()
      ..moveTo(8, size.height * 0.34)
      ..quadraticBezierTo(size.width * 0.08, 4, size.width * 0.22, 4)
      ..lineTo(size.width * 0.78, 4)
      ..quadraticBezierTo(
        size.width * 0.92,
        4,
        size.width - 8,
        size.height * 0.34,
      )
      ..lineTo(size.width - 18, size.height - 12)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height + 4,
        18,
        size.height - 12,
      )
      ..close();

    canvas.drawPath(
      shellPath,
      Paint()
        ..shader = ui.Gradient.linear(rect.topLeft, rect.bottomRight, [
          Colors.white.withValues(alpha: 0.045),
          Colors.white.withValues(alpha: 0.014),
        ]),
    );

    canvas.drawPath(
      shellPath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.topRight,
          [
            Colors.white.withValues(alpha: 0.26),
            VaultXColors.premiumGold.withValues(alpha: 0.2),
            Colors.white.withValues(alpha: 0.03),
          ],
          [0, 0.46, 1],
        ),
    );

    final visor = Path()
      ..moveTo(24, size.height * 0.72)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.48,
        size.width - 24,
        size.height * 0.72,
      );

    canvas.drawPath(
      visor,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.05),
    );

    final metrics = visor.computeMetrics().toList(growable: false);
    if (metrics.isNotEmpty) {
      final metric = metrics.first;
      final activePath = metric.extractPath(0, metric.length * progress);
      canvas.drawPath(
        activePath,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.linear(
            Offset(24, size.height * 0.72),
            Offset(size.width - 24, size.height * 0.72),
            [
              const Color(0xFF2563EB).withValues(alpha: 0.72),
              warning.withValues(alpha: 0.9),
            ],
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EnergyHudPainter oldDelegate) {
    return progress != oldDelegate.progress;
  }
}

class _DigFlash extends StatelessWidget {
  const _DigFlash({required this.version});

  final int version;

  @override
  Widget build(BuildContext context) {
    if (version == 0) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: ColoredBox(key: ValueKey(version), color: Colors.white)
          .animate()
          .fade(
            begin: 0.92,
            end: 0,
            duration: 520.ms,
            curve: Curves.easeOutCubic,
          )
          .scaleXY(
            begin: 1,
            end: 1.04,
            duration: 520.ms,
            curve: Curves.easeOutCubic,
          ),
    );
  }
}
