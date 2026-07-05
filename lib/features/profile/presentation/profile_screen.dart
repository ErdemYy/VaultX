import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/navy_gradient_background.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: NavyGradientBackground(
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPersistentHeader(
                pinned: true,
                delegate: _IdentityHeaderDelegate(
                  minExtentValue: 128,
                  maxExtentValue: 236,
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 28 + bottomInset),
                sliver: SliverList.list(
                  children: [
                    const _SectionLabel(
                      title: 'Vault Metrics',
                      subtitle: 'Live identity telemetry',
                    ),
                    const SizedBox(height: 12),
                    const _StatsGrid(),
                    const SizedBox(height: 22),
                    _ProfileActionPanel(
                      onSettings: () {
                        HapticFeedback.lightImpact();
                        context.go('/settings');
                      },
                      onVaultPass: () {
                        HapticFeedback.lightImpact();
                        context.go('/premium');
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IdentityHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _IdentityHeaderDelegate({
    required this.minExtentValue,
    required this.maxExtentValue,
  });

  final double minExtentValue;
  final double maxExtentValue;

  @override
  double get minExtent => minExtentValue;

  @override
  double get maxExtent => maxExtentValue;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final shrink = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            VaultXColors.deepSpace.withValues(alpha: 0.95),
            VaultXColors.deepSpace.withValues(alpha: 0.72),
            VaultXColors.deepSpace.withValues(alpha: 0),
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 10 - shrink * 4),
        child: HolographicIdCard(shrink: shrink),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _IdentityHeaderDelegate oldDelegate) {
    return minExtentValue != oldDelegate.minExtentValue ||
        maxExtentValue != oldDelegate.maxExtentValue;
  }
}

class HolographicIdCard extends StatefulWidget {
  const HolographicIdCard({required this.shrink, super.key});

  final double shrink;

  @override
  State<HolographicIdCard> createState() => _HolographicIdCardState();
}

class _HolographicIdCardState extends State<HolographicIdCard>
    with TickerProviderStateMixin {
  late final AnimationController _orbitController;
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _orbitController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: Listenable.merge([_orbitController, _floatController]),
        builder: (context, child) {
          final shrink = widget.shrink;
          final floatY =
              math.sin(_floatController.value * math.pi * 2) * (4 - shrink * 3);
          final avatarSize = ui.lerpDouble(92, 58, shrink)!;

          return Transform.translate(
            offset: Offset(0, floatY),
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateX(0.035 * (1 - shrink))
                ..rotateY(-0.045 * (1 - shrink)),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: CustomPaint(
                    foregroundPainter: _IdCardBorderPainter(shrink: shrink),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: const Color(0xFF070B14).withValues(alpha: 0.58),
                        boxShadow: [
                          BoxShadow(
                            color: VaultXColors.deepNavy.withValues(
                              alpha: 0.22 * (1 - shrink * 0.45),
                            ),
                            blurRadius: 34,
                            spreadRadius: -8,
                          ),
                          BoxShadow(
                            color: VaultXColors.premiumGold.withValues(
                              alpha: 0.08 * (1 - shrink * 0.4),
                            ),
                            blurRadius: 30,
                            spreadRadius: -10,
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: ui.lerpDouble(18, 14, shrink)!,
                          vertical: ui.lerpDouble(18, 12, shrink)!,
                        ),
                        child: Row(
                          children: [
                            SizedBox.square(
                              dimension: avatarSize,
                              child: CustomPaint(
                                painter: _HexAvatarPainter(
                                  orbit: _orbitController.value,
                                  levelProgress: 0.72,
                                  shrink: shrink,
                                ),
                              ),
                            ),
                            SizedBox(width: ui.lerpDouble(16, 12, shrink)!),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Vault Explorer',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleLarge?.copyWith(
                                      color: VaultXColors.porcelain,
                                      fontWeight: FontWeight.w800,
                                      fontSize: ui.lerpDouble(24, 18, shrink),
                                    ),
                                  ),
                                  SizedBox(
                                    height: ui.lerpDouble(7, 4, shrink)!,
                                  ),
                                  Row(
                                    children: [
                                      const _VipBadge(),
                                      const SizedBox(width: 10),
                                      Flexible(
                                        child: Text(
                                          'Level 07',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.labelMedium
                                              ?.copyWith(
                                                color: VaultXColors.crystalBlue
                                                    .withValues(alpha: 0.82),
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (shrink < 0.6) ...[
                                    const SizedBox(height: 10),
                                    Text(
                                      'Digital identity synced to premium vault layer.',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: VaultXColors.porcelain
                                            .withValues(alpha: 0.52),
                                        height: 1.3,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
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

class _StatsGrid extends StatelessWidget {
  const _StatsGrid();

  static const _stats = [
    _ProfileStat(label: 'Vaults Opened', value: 128, suffix: ''),
    _ProfileStat(label: 'Crystals', value: 12800, suffix: ''),
    _ProfileStat(label: 'Streak', value: 21, suffix: 'd'),
    _ProfileStat(label: 'Rank', value: 7, suffix: ''),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final spacing = constraints.maxWidth < 360 ? 10.0 : 12.0;
        final tileWidth = (constraints.maxWidth - spacing) / 2;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (var index = 0; index < _stats.length; index++)
              SizedBox(
                width: tileWidth,
                child: _StatGlassTile(stat: _stats[index], index: index),
              ),
          ],
        );
      },
    );
  }
}

class _StatGlassTile extends StatelessWidget {
  const _StatGlassTile({required this.stat, required this.index});

  final _ProfileStat stat;
  final int index;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: stat.value.toDouble()),
      duration: Duration(milliseconds: 900 + index * 120),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: CustomPaint(
              foregroundPainter: const _GlassTileBorderPainter(),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white.withValues(alpha: 0.026),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatStat(value.round(), stat.suffix),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.headlineSmall?.copyWith(
                          color: VaultXColors.porcelain,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        stat.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelMedium?.copyWith(
                          color: VaultXColors.porcelain.withValues(alpha: 0.54),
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
      },
    );
  }

  String _formatStat(int value, String suffix) {
    if (value >= 10000) {
      final compact = (value / 1000).toStringAsFixed(1);
      return '${compact}K$suffix';
    }

    return '$value$suffix';
  }
}

class _ProfileActionPanel extends StatelessWidget {
  const _ProfileActionPanel({
    required this.onSettings,
    required this.onVaultPass,
  });

  final VoidCallback onSettings;
  final VoidCallback onVaultPass;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionLabel(
          title: 'System Control',
          subtitle: 'Identity, pass, and device protocol',
        ),
        const SizedBox(height: 12),
        _ActionGlassRow(
          title: 'Settings Console',
          subtitle: 'Notifications, sound, haptic layer',
          accent: VaultXColors.crystalBlue,
          onTap: onSettings,
        ),
        const SizedBox(height: 10),
        _ActionGlassRow(
          title: 'Vault Pass',
          subtitle: 'VIP black-card privileges',
          accent: VaultXColors.premiumGold,
          onTap: onVaultPass,
        ),
      ],
    );
  }
}

class _ActionGlassRow extends StatelessWidget {
  const _ActionGlassRow({
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.white.withValues(alpha: 0.024),
              border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
              child: Row(
                children: [
                  CustomPaint(
                    painter: _ActionGlyphPainter(color: accent),
                    child: const SizedBox.square(dimension: 42),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(
                            color: VaultXColors.porcelain,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelMedium?.copyWith(
                            color: VaultXColors.porcelain.withValues(
                              alpha: 0.52,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: accent.withValues(alpha: 0.8),
                    size: 24,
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

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: textTheme.titleLarge?.copyWith(
            color: VaultXColors.porcelain,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: textTheme.bodySmall?.copyWith(
            color: VaultXColors.porcelain.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}

class _VipBadge extends StatelessWidget {
  const _VipBadge();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            VaultXColors.premiumGold.withValues(alpha: 0.34),
            const Color(0xFFAA7C11).withValues(alpha: 0.18),
          ],
        ),
        border: Border.all(
          color: VaultXColors.premiumGold.withValues(alpha: 0.46),
        ),
        boxShadow: [
          BoxShadow(
            color: VaultXColors.premiumGold.withValues(alpha: 0.2),
            blurRadius: 18,
            spreadRadius: -3,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          'VIP Status',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: VaultXColors.paleGold,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _IdCardBorderPainter extends CustomPainter {
  const _IdCardBorderPainter({required this.shrink});

  final double shrink;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = BorderRadius.circular(8).toRRect(rect.deflate(0.5));

    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          [
            Colors.white.withValues(alpha: 0.18),
            VaultXColors.deepNavy.withValues(alpha: 0.22),
            VaultXColors.premiumGold.withValues(alpha: 0.18 * (1 - shrink)),
          ],
          const [0, 0.55, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _IdCardBorderPainter oldDelegate) {
    return shrink != oldDelegate.shrink;
  }
}

class _HexAvatarPainter extends CustomPainter {
  const _HexAvatarPainter({
    required this.orbit,
    required this.levelProgress,
    required this.shrink,
  });

  final double orbit;
  final double levelProgress;
  final double shrink;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.36;
    final hex = Path();

    for (var i = 0; i < 6; i++) {
      final angle = -math.pi / 2 + i * math.pi / 3;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      if (i == 0) {
        hex.moveTo(point.dx, point.dy);
      } else {
        hex.lineTo(point.dx, point.dy);
      }
    }
    hex.close();

    canvas.drawCircle(
      center,
      radius * 1.45,
      Paint()
        ..shader = ui.Gradient.radial(center, radius * 1.55, [
          VaultXColors.deepNavy.withValues(alpha: 0.34),
          Colors.transparent,
        ]),
    );

    canvas.drawPath(
      hex,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(size.width * 0.2, size.height * 0.12),
          Offset(size.width * 0.82, size.height * 0.9),
          [
            VaultXColors.crystalBlue.withValues(alpha: 0.32),
            VaultXColors.deepNavy.withValues(alpha: 0.5),
            Colors.black.withValues(alpha: 0.2),
          ],
          const [0, 0.56, 1],
        ),
    );

    canvas.drawPath(
      hex,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = Colors.white.withValues(alpha: 0.24),
    );

    final orbitRect = Rect.fromCircle(center: center, radius: radius * 1.23);
    final startAngle = orbit * math.pi * 2 - math.pi / 2;
    canvas.drawArc(
      orbitRect,
      startAngle,
      math.pi * 2 * levelProgress,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3.1 - shrink
        ..shader = ui.Gradient.sweep(
          center,
          [
            Colors.transparent,
            const Color(0xFF2563EB).withValues(alpha: 0.95),
            VaultXColors.crystalBlue.withValues(alpha: 0.72),
            Colors.transparent,
          ],
          const [0, 0.35, 0.78, 1],
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    final initialsStyle = TextStyle(
      color: VaultXColors.porcelain.withValues(alpha: 0.92),
      fontSize: size.shortestSide * 0.23,
      fontWeight: FontWeight.w900,
      letterSpacing: 0,
    );
    final painter = TextPainter(
      text: TextSpan(text: 'VX', style: initialsStyle),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _HexAvatarPainter oldDelegate) {
    return orbit != oldDelegate.orbit ||
        levelProgress != oldDelegate.levelProgress ||
        shrink != oldDelegate.shrink;
  }
}

class _GlassTileBorderPainter extends CustomPainter {
  const _GlassTileBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = BorderRadius.circular(8).toRRect(rect.deflate(0.5));
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85
        ..shader = ui.Gradient.linear(rect.topLeft, rect.bottomRight, [
          Colors.white.withValues(alpha: 0.14),
          VaultXColors.deepNavy.withValues(alpha: 0.1),
        ]),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ActionGlyphPainter extends CustomPainter {
  const _ActionGlyphPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(
      center,
      size.width * 0.44,
      Paint()
        ..shader = ui.Gradient.radial(center, size.width * 0.5, [
          color.withValues(alpha: 0.32),
          Colors.transparent,
        ]),
    );
    canvas.drawCircle(
      center,
      size.width * 0.26,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = color.withValues(alpha: 0.72),
    );
    canvas.drawCircle(
      center,
      3.2,
      Paint()..color = VaultXColors.porcelain.withValues(alpha: 0.82),
    );
  }

  @override
  bool shouldRepaint(covariant _ActionGlyphPainter oldDelegate) {
    return color != oldDelegate.color;
  }
}

class _ProfileStat {
  const _ProfileStat({
    required this.label,
    required this.value,
    required this.suffix,
  });

  final String label;
  final int value;
  final String suffix;
}
