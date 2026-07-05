import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/navy_gradient_background.dart';
import 'widgets/holographic_card.dart';

class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key});

  static const _items = [
    CollectionArtifact(
      title: 'Solar Vault Shard',
      subtitle: 'Genesis drop',
      rarity: HolographicCardRarity.legendary,
      unlocked: true,
    ),
    CollectionArtifact(
      title: 'Amethyst Cipher',
      subtitle: 'Deep mine relic',
      rarity: HolographicCardRarity.rare,
      unlocked: true,
    ),
    CollectionArtifact(
      title: 'Azure Keyline',
      subtitle: 'Daily vault mint',
      rarity: HolographicCardRarity.common,
      unlocked: true,
    ),
    CollectionArtifact(
      title: 'Prism Anchor',
      subtitle: 'Rare resonance',
      rarity: HolographicCardRarity.rare,
      unlocked: true,
    ),
    CollectionArtifact(
      title: 'Obsidian Halo',
      subtitle: 'Locked anomaly',
      rarity: HolographicCardRarity.legendary,
      unlocked: false,
    ),
    CollectionArtifact(
      title: 'Silent Core',
      subtitle: 'Locked anomaly',
      rarity: HolographicCardRarity.common,
      unlocked: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final unlocked = _items.where((item) => item.unlocked).length;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: NavyGradientBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 18 + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CollectionHeader(
                  unlockedCount: unlocked,
                  totalCount: _items.length,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final spacing = constraints.maxWidth < 390 ? 14.0 : 16.0;
                      final columns = constraints.maxWidth >= 720 ? 3 : 2;
                      final cardWidth =
                          (constraints.maxWidth - spacing * (columns - 1)) /
                          columns;

                      return SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              for (final item in _items)
                                SizedBox(
                                  width: cardWidth,
                                  child: HolographicCard(
                                    title: item.title,
                                    subtitle: item.subtitle,
                                    rarity: item.rarity,
                                    unlocked: item.unlocked,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CollectionHeader extends StatelessWidget {
  const _CollectionHeader({
    required this.unlockedCount,
    required this.totalCount,
  });

  final int unlockedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Collection',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.headlineMedium?.copyWith(
                  color: VaultXColors.porcelain,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _CollectionCounter(
              unlockedCount: unlockedCount,
              totalCount: totalCount,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Tilt unlocked artifacts to inspect their holographic foil.',
          style: textTheme.bodyMedium?.copyWith(
            color: VaultXColors.porcelain.withValues(alpha: 0.62),
          ),
        ),
      ],
    );
  }
}

class _CollectionCounter extends StatelessWidget {
  const _CollectionCounter({
    required this.unlockedCount,
    required this.totalCount,
  });

  final int unlockedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.white.withValues(alpha: 0.035),
        border: Border.all(
          color: VaultXColors.premiumGold.withValues(alpha: 0.26),
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        '$unlockedCount/$totalCount',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: VaultXColors.paleGold.withValues(alpha: 0.84),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class CollectionArtifact {
  const CollectionArtifact({
    required this.title,
    required this.subtitle,
    required this.rarity,
    required this.unlocked,
  });

  final String title;
  final String subtitle;
  final HolographicCardRarity rarity;
  final bool unlocked;
}
