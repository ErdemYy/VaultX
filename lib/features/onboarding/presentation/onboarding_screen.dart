import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/painters/rare_crystal_painter.dart';
import '../../../shared/painters/vault_crystal_painter.dart';
import '../../../shared/widgets/glass_panel.dart';
import '../../../shared/widgets/navy_gradient_background.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  var _currentPage = 0;

  static const _slides = [
    _OnboardingSlide(
      title: 'Open Your Daily Vault',
      body:
          'Reveal a polished reward ritual designed for focus, scarcity, and momentum.',
      visual: _OnboardingVisual.vault,
    ),
    _OnboardingSlide(
      title: 'Collect Rare Crystals',
      body:
          'Build a futuristic reserve of limited crystals with a premium daily cadence.',
      visual: _OnboardingVisual.crystal,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: NavyGradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopMark(currentPage: _currentPage, totalPages: _slides.length),
                const SizedBox(height: 22),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (index) {
                      setState(() => _currentPage = index);
                    },
                    itemBuilder: (context, index) {
                      return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: _OnboardingGlass(slide: _slides[index]),
                          )
                          .animate(target: _currentPage == index ? 1 : 0)
                          .fade(begin: 0.72, end: 1, duration: 420.ms)
                          .scale(
                            begin: const Offset(0.96, 0.96),
                            end: const Offset(1, 1),
                            duration: 420.ms,
                            curve: Curves.easeOutCubic,
                          );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                _PageDots(currentPage: _currentPage, count: _slides.length),
                const SizedBox(height: 24),
                FuturisticGetStartedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    context.go('/home');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopMark extends StatelessWidget {
  const _TopMark({required this.currentPage, required this.totalPages});

  final int currentPage;
  final int totalPages;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                VaultXColors.premiumGold.withValues(alpha: 0.84),
                VaultXColors.deepNavy.withValues(alpha: 0.88),
              ],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
          child: Icon(
            Icons.diamond_rounded,
            size: 19,
            color: VaultXColors.porcelain.withValues(alpha: 0.94),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'VAULTX',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const Spacer(),
        Text(
          '${currentPage + 1}/$totalPages',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: VaultXColors.paleGold.withValues(alpha: 0.72),
          ),
        ),
      ],
    );
  }
}

class _OnboardingGlass extends StatelessWidget {
  const _OnboardingGlass({required this.slide});

  final _OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 460;
        final maxVisualByWidth = constraints.maxWidth * 0.66;
        final maxVisualByHeight =
            constraints.maxHeight * (compact ? 0.39 : 0.46);
        final visualSize = math
            .min(maxVisualByWidth, maxVisualByHeight)
            .clamp(118.0, 286.0)
            .toDouble();
        final titleStyle = compact
            ? textTheme.titleLarge
            : textTheme.headlineSmall;

        return GlassPanel(
          padding: EdgeInsets.fromLTRB(
            24,
            compact ? 22 : 28,
            24,
            compact ? 22 : 26,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: visualSize,
                height: visualSize,
                child: _SlideVisual(visual: slide.visual),
              ),
              SizedBox(height: compact ? 18 : 34),
              Text(
                slide.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                style: titleStyle?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: VaultXColors.porcelain,
                ),
              ),
              SizedBox(height: compact ? 10 : 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  slide.body,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  style: textTheme.bodyMedium?.copyWith(
                    height: 1.45,
                    color: VaultXColors.porcelain.withValues(alpha: 0.68),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SlideVisual extends StatelessWidget {
  const _SlideVisual({required this.visual});

  final _OnboardingVisual visual;

  @override
  Widget build(BuildContext context) {
    final painter = switch (visual) {
      _OnboardingVisual.vault => const VaultCrystalPainter(),
      _OnboardingVisual.crystal => const RareCrystalPainter(),
    };

    return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(0.12)
            ..rotateY(visual == _OnboardingVisual.vault ? -0.24 : 0.16),
          child: ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  VaultXColors.premiumGold.withValues(alpha: 0.58),
                  Colors.white.withValues(alpha: 0.2),
                  VaultXColors.crystalBlue.withValues(alpha: 0.36),
                ],
              ).createShader(bounds);
            },
            child: CustomPaint(painter: painter),
          ),
        )
        .animate(
          onPlay: (controller) {
            controller.repeat(reverse: true);
          },
        )
        .moveY(
          begin: -5,
          end: 5,
          duration: 3000.ms,
          curve: Curves.easeInOutSine,
        );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.currentPage, required this.count});

  final int currentPage;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = currentPage == index;

        return AnimatedContainer(
          duration: 260.ms,
          curve: Curves.easeOutCubic,
          width: isActive ? 26 : 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: isActive
                ? VaultXColors.premiumGold
                : Colors.white.withValues(alpha: 0.18),
          ),
        );
      }),
    );
  }
}

class FuturisticGetStartedButton extends StatefulWidget {
  const FuturisticGetStartedButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  State<FuturisticGetStartedButton> createState() =>
      _FuturisticGetStartedButtonState();
}

class _FuturisticGetStartedButtonState
    extends State<FuturisticGetStartedButton> {
  var _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapCancel: () => setState(() => _isPressed = false),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1,
        duration: 110.ms,
        curve: Curves.easeOutCubic,
        child: Container(
          height: 58,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0B1B45), Color(0xFF123A80), Color(0xFF071125)],
            ),
            border: Border.all(
              color: VaultXColors.premiumGold.withValues(alpha: 0.46),
            ),
            boxShadow: [
              BoxShadow(
                color: VaultXColors.premiumGold.withValues(alpha: 0.22),
                blurRadius: 26,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Get Started',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: VaultXColors.porcelain,
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                Icons.arrow_forward_rounded,
                color: VaultXColors.paleGold.withValues(alpha: 0.9),
                size: 21,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.title,
    required this.body,
    required this.visual,
  });

  final String title;
  final String body;
  final _OnboardingVisual visual;
}

enum _OnboardingVisual { vault, crystal }
