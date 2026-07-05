import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/navy_gradient_background.dart';
import 'widgets/safe_cracker_dial.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  var _selectedNavIndex = 0;
  var _vaultOpened = false;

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
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _PremiumStatBar(),
                    const SizedBox(height: 26),
                    _MissionHeader(vaultOpened: _vaultOpened),
                    const SizedBox(height: 18),
                    Expanded(
                      child: Center(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final dialSize = constraints.biggest.shortestSide
                                .clamp(280.0, 430.0)
                                .toDouble();

                            return SizedBox.square(
                              dimension: dialSize,
                              child: SafeCrackerDial(
                                onUnlocked: () {
                                  setState(() => _vaultOpened = true);
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 118 + bottomInset),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: bottomInset + 20,
              child: _FloatingGlassNav(
                selectedIndex: _selectedNavIndex,
                onSelected: (index) {
                  if (index == 1) {
                    context.go('/dig');
                    return;
                  }
                  if (index == 2) {
                    context.go('/collection');
                    return;
                  }
                  if (index == 3) {
                    context.go('/profile');
                    return;
                  }
                  setState(() => _selectedNavIndex = index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumStatBar extends StatelessWidget {
  const _PremiumStatBar();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.025),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: VaultXColors.premiumGold.withValues(alpha: 0.32),
              width: 0.8,
            ),
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: _StatCell(
                    icon: Icons.diamond_rounded,
                    label: 'Crystals',
                    value: '12.8K',
                  ),
                ),
                _StatDivider(),
                Expanded(
                  child: _StatCell(
                    icon: Icons.military_tech_rounded,
                    label: 'Level',
                    value: '07',
                  ),
                ),
                _StatDivider(),
                Expanded(
                  child: _StatCell(
                    icon: Icons.bolt_rounded,
                    label: 'Energy',
                    value: '86',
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

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                VaultXColors.deepNavy.withValues(alpha: 0.64),
                VaultXColors.deepSpace.withValues(alpha: 0.9),
              ],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
          ),
          child: Icon(
            icon,
            size: 18,
            color: VaultXColors.paleGold.withValues(alpha: 0.9),
          ),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: VaultXColors.porcelain,
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: VaultXColors.porcelain.withValues(alpha: 0.54),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            VaultXColors.premiumGold.withValues(alpha: 0.26),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

class _MissionHeader extends StatelessWidget {
  const _MissionHeader({required this.vaultOpened});

  final bool vaultOpened;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Safe Cracker',
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: VaultXColors.porcelain,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          vaultOpened
              ? 'Vault unlocked. Claim sequence is warming up.'
              : 'Rotate the dial and hold the golden resonance.',
          style: textTheme.bodyMedium?.copyWith(
            color: VaultXColors.porcelain.withValues(alpha: 0.62),
          ),
        ),
      ],
    );
  }
}

class _FloatingGlassNav extends StatelessWidget {
  const _FloatingGlassNav({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _items = [
    _NavItem(icon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.explore_rounded, label: 'Dig'),
    _NavItem(icon: Icons.auto_awesome_rounded, label: 'Collection'),
    _NavItem(icon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth.isFinite
              ? constraints.maxWidth
              : 336.0;
          final itemWidth = ((maxWidth - 20) / _items.length)
              .clamp(58.0, 74.0)
              .toDouble();

          return ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: Colors.white.withValues(alpha: 0.035),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.08),
                    width: 0.8,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: VaultXColors.deepNavy.withValues(alpha: 0.22),
                      blurRadius: 32,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var index = 0; index < _items.length; index++)
                        _FloatingNavItem(
                          item: _items[index],
                          width: itemWidth,
                          selected: selectedIndex == index,
                          onTap: () => onSelected(index),
                        ),
                    ],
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

class _FloatingNavItem extends StatelessWidget {
  const _FloatingNavItem({
    required this.item,
    required this.width,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final double width;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: item.label,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width,
          height: 50,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                item.icon,
                size: 23,
                color: selected
                    ? VaultXColors.porcelain
                    : VaultXColors.porcelain.withValues(alpha: 0.48),
              ),
              const SizedBox(height: 6),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: selected ? 7 : 4,
                height: selected ? 7 : 4,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? VaultXColors.premiumGold
                      : Colors.transparent,
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: VaultXColors.premiumGold.withValues(
                              alpha: 0.72,
                            ),
                            blurRadius: 14,
                            spreadRadius: 2,
                          ),
                        ]
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}
