import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class NavyGradientBackground extends StatefulWidget {
  const NavyGradientBackground({required this.child, super.key});

  final Widget child;

  @override
  State<NavyGradientBackground> createState() => _NavyGradientBackgroundState();
}

class _NavyGradientBackgroundState extends State<NavyGradientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            VaultXColors.deepSpace,
            VaultXColors.obsidian,
            VaultXColors.voidBlack,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final phase = _controller.value * math.pi * 2;

              return Stack(
                fit: StackFit.expand,
                children: [
                  _AmbientField(
                    diameter: 560,
                    color: VaultXColors.deepNavy,
                    opacity: 0.24,
                    alignment: Alignment(
                      -0.82 + math.sin(phase) * 0.1,
                      -0.58 + math.cos(phase * 0.8) * 0.08,
                    ),
                  ),
                  _AmbientField(
                    diameter: 460,
                    color: VaultXColors.premiumGold,
                    opacity: 0.12,
                    alignment: Alignment(
                      0.78 + math.cos(phase * 0.72) * 0.08,
                      0.58 + math.sin(phase * 0.64) * 0.1,
                    ),
                  ),
                ],
              );
            },
          ),
          ClipRect(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 100, sigmaY: 100),
              child: const SizedBox.expand(),
            ),
          ),
          Positioned.fill(child: widget.child),
        ],
      ),
    );
  }
}

class _AmbientField extends StatelessWidget {
  const _AmbientField({
    required this.diameter,
    required this.color,
    required this.opacity,
    required this.alignment,
  });

  final double diameter;
  final Color color;
  final double opacity;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: opacity),
              color.withValues(alpha: opacity * 0.36),
              Colors.transparent,
            ],
            stops: const [0, 0.42, 1],
          ),
        ),
      ),
    );
  }
}
