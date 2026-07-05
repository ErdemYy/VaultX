import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/energy_capsule_modal.dart';
import '../../../shared/widgets/navy_gradient_background.dart';
import 'widgets/mission_cyber_card.dart';

class MissionsScreen extends StatefulWidget {
  const MissionsScreen({super.key});

  @override
  State<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends State<MissionsScreen> {
  final _claimedMissionIds = <String>{};

  static const _missions = [
    _DailyMission(
      id: 'vault-open',
      title: 'Open Daily Vault',
      command: 'Complete one secure dial sequence before reset.',
      reward: '+60 Crystals',
      current: 1,
      target: 1,
    ),
    _DailyMission(
      id: 'crystal-fracture',
      title: 'Fracture Crystal Nodes',
      command: 'Strike three precision weak points in Dig Zone.',
      reward: '+2 Energy',
      current: 2,
      target: 3,
    ),
    _DailyMission(
      id: 'collection-sync',
      title: 'Sync Artifact Index',
      command: 'Inspect four recovered artifacts in Collection.',
      reward: '+90 XP',
      current: 4,
      target: 4,
    ),
    _DailyMission(
      id: 'premium-scan',
      title: 'Run VIP Scan',
      command: 'Visit Vault Pass and verify the black-card layer.',
      reward: '+1 Rare Key',
      current: 0,
      target: 1,
    ),
    _DailyMission(
      id: 'sponsor-uplink',
      title: 'Sponsor Uplink',
      command: 'Recharge the reactor and restore dig capacity.',
      reward: '+3 Dig Energy',
      current: 1,
      target: 1,
    ),
  ];

  void _claimMission(String id) {
    setState(() => _claimedMissionIds.add(id));
  }

  Future<void> _openEnergyCapsule() async {
    HapticFeedback.lightImpact();
    await showEnergyCapsuleModal(context, energyReward: 3);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final activeMissions = _missions
        .where((mission) => !_claimedMissionIds.contains(mission.id))
        .toList(growable: false);
    final completedMissions = _missions
        .where((mission) => _claimedMissionIds.contains(mission.id))
        .toList(growable: false);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: NavyGradientBackground(
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: _MissionCommandHeader(
                    activeCount: activeMissions.length,
                    completedCount: completedMissions.length,
                    onEnergyTap: _openEnergyCapsule,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 20)),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 24 + bottomInset),
                sliver: SliverList.builder(
                  itemCount:
                      activeMissions.length +
                      (completedMissions.isEmpty ? 0 : 1),
                  itemBuilder: (context, index) {
                    if (index == activeMissions.length) {
                      return Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: _CompletedDock(missions: completedMissions),
                          )
                          .animate(delay: Duration(milliseconds: 150 * index))
                          .fadeIn(duration: 520.ms, curve: Curves.easeOutCubic)
                          .slideY(
                            begin: 0.12,
                            end: 0,
                            duration: 520.ms,
                            curve: Curves.easeOutCubic,
                          );
                    }

                    final mission = activeMissions[index];

                    return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: MissionCyberCard(
                            key: ValueKey(mission.id),
                            title: mission.title,
                            command: mission.command,
                            reward: mission.reward,
                            current: mission.current,
                            target: mission.target,
                            onClaimed: () => _claimMission(mission.id),
                          ),
                        )
                        .animate(delay: Duration(milliseconds: 150 * index))
                        .fadeIn(duration: 580.ms, curve: Curves.easeOutCubic)
                        .slideY(
                          begin: 0.16,
                          end: 0,
                          duration: 580.ms,
                          curve: Curves.easeOutCubic,
                        );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MissionCommandHeader extends StatelessWidget {
  const _MissionCommandHeader({
    required this.activeCount,
    required this.completedCount,
    required this.onEnergyTap,
  });

  final int activeCount;
  final int completedCount;
  final VoidCallback onEnergyTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CustomPaint(
              painter: const _RadarGlyphPainter(),
              child: const SizedBox.square(dimension: 48),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Missions',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.headlineMedium?.copyWith(
                      color: VaultXColors.porcelain,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Command Center',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelLarge?.copyWith(
                      color: VaultXColors.crystalBlue.withValues(alpha: 0.72),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.white.withValues(alpha: 0.025),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: _HeaderStat(
                        label: 'Active',
                        value: '$activeCount',
                        color: const Color(0xFF2563EB),
                      ),
                    ),
                    const _HeaderDivider(),
                    Expanded(
                      child: _HeaderStat(
                        label: 'Claimed',
                        value: '$completedCount',
                        color: const Color(0xFF10B981),
                      ),
                    ),
                    const SizedBox(width: 12),
                    _EnergyUplinkButton(onTap: onEnergyTap),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeaderStat extends StatelessWidget {
  const _HeaderStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: textTheme.titleLarge?.copyWith(
            color: VaultXColors.porcelain,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: color.withValues(alpha: 0.82),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _EnergyUplinkButton extends StatelessWidget {
  const _EnergyUplinkButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 46,
        constraints: const BoxConstraints(minWidth: 118),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              VaultXColors.deepNavy.withValues(alpha: 0.95),
              const Color(0xFF071327).withValues(alpha: 0.96),
            ],
          ),
          border: Border.all(
            color: VaultXColors.crystalBlue.withValues(alpha: 0.24),
          ),
          boxShadow: [
            BoxShadow(
              color: VaultXColors.deepNavy.withValues(alpha: 0.28),
              blurRadius: 22,
            ),
          ],
        ),
        child: Center(
          child: Text(
            'Energy Uplink',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: VaultXColors.porcelain,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _CompletedDock extends StatelessWidget {
  const _CompletedDock({required this.missions});

  final List<_DailyMission> missions;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFF030A08).withValues(alpha: 0.5),
            border: Border.all(
              color: const Color(0xFF10B981).withValues(alpha: 0.18),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Completed',
                  style: textTheme.titleSmall?.copyWith(
                    color: const Color(0xFF6EE7B7),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final mission in missions)
                      _CompletedChip(label: mission.title),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CompletedChip extends StatelessWidget {
  const _CompletedChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFF10B981).withValues(alpha: 0.08),
        border: Border.all(
          color: const Color(0xFF10B981).withValues(alpha: 0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: VaultXColors.porcelain.withValues(alpha: 0.78),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _HeaderDivider extends StatelessWidget {
  const _HeaderDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            VaultXColors.crystalBlue.withValues(alpha: 0.18),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

class _RadarGlyphPainter extends CustomPainter {
  const _RadarGlyphPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Offset.zero & size;

    canvas.drawCircle(
      center,
      size.width * 0.48,
      Paint()
        ..shader = ui.Gradient.radial(center, size.width * 0.5, [
          VaultXColors.deepNavy.withValues(alpha: 0.5),
          Colors.transparent,
        ]),
    );

    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(
        center,
        size.width * (0.13 * i),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.75
          ..color = VaultXColors.crystalBlue.withValues(alpha: 0.14),
      );
    }

    canvas.drawArc(
      rect.deflate(7),
      -0.62,
      1.1,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.sweep(
          center,
          [
            VaultXColors.premiumGold.withValues(alpha: 0),
            VaultXColors.premiumGold.withValues(alpha: 0.95),
            VaultXColors.premiumGold.withValues(alpha: 0),
          ],
          [0, 0.5, 1],
        ),
    );

    canvas.drawCircle(
      center,
      3.2,
      Paint()..color = VaultXColors.paleGold.withValues(alpha: 0.92),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DailyMission {
  const _DailyMission({
    required this.id,
    required this.title,
    required this.command,
    required this.reward,
    required this.current,
    required this.target,
  });

  final String id;
  final String title;
  final String command;
  final String reward;
  final int current;
  final int target;
}
