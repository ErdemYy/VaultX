import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../services/firebase_service.dart';
import '../../../shared/painters/vault_crystal_painter.dart';
import '../../../shared/widgets/navy_gradient_background.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shineController;
  var _exiting = false;

  @override
  void initState() {
    super.initState();
    _shineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..repeat();
    _bootstrap();
  }

  @override
  void dispose() {
    _shineController.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    await Future.wait([
      FirebaseService.initialize(),
      Future<void>.delayed(const Duration(milliseconds: 2500)),
    ]);

    if (!mounted) {
      return;
    }

    setState(() => _exiting = true);
    await Future<void>.delayed(const Duration(milliseconds: 520));

    if (!mounted) {
      return;
    }

    context.go('/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: NavyGradientBackground(
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedOpacity(
              opacity: _exiting ? 0 : 1,
              duration: 520.ms,
              curve: Curves.easeOutCubic,
              child: AnimatedScale(
                scale: _exiting ? 1.08 : 1,
                duration: 520.ms,
                curve: Curves.easeOutCubic,
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(
                    sigmaX: _exiting ? 8 : 0,
                    sigmaY: _exiting ? 8 : 0,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ProgrammaticVault(shineController: _shineController)
                            .animate(
                              onPlay: (controller) {
                                controller.repeat(reverse: true);
                              },
                            )
                            .moveY(
                              begin: -8,
                              end: 8,
                              duration: 2600.ms,
                              curve: Curves.easeInOutSine,
                            )
                            .scale(
                              begin: const Offset(0.985, 0.985),
                              end: const Offset(1.015, 1.015),
                              duration: 2600.ms,
                              curve: Curves.easeInOutSine,
                            ),
                        const SizedBox(height: 34),
                        Text(
                          'VAULTX',
                          style: Theme.of(context).textTheme.headlineLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: VaultXColors.porcelain,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Premium Daily Reward',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: VaultXColors.paleGold.withValues(
                                  alpha: 0.74,
                                ),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: _exiting ? 0.52 : 0,
                duration: 420.ms,
                curve: Curves.easeOutCubic,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        VaultXColors.paleGold.withValues(alpha: 0.38),
                        VaultXColors.deepNavy.withValues(alpha: 0.18),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgrammaticVault extends StatelessWidget {
  const _ProgrammaticVault({required this.shineController});

  final AnimationController shineController;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: shineController,
      builder: (context, child) {
        final shift = -1.3 + shineController.value * 2.6;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(0.2)
            ..rotateY(-0.3),
          child: ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment(shift, -1),
                end: Alignment(shift + 0.74, 1),
                colors: [
                  VaultXColors.deepNavy.withValues(alpha: 0.42),
                  VaultXColors.premiumGold.withValues(alpha: 0.86),
                  Colors.white.withValues(alpha: 0.58),
                  VaultXColors.crystalBlue.withValues(alpha: 0.32),
                ],
                stops: const [0, 0.42, 0.5, 1],
              ).createShader(bounds);
            },
            child: const CustomPaint(
              size: Size(226, 226),
              painter: VaultCrystalPainter(),
            ),
          ),
        );
      },
    );
  }
}
