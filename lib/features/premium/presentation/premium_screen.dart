import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({super.key});

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen>
    with TickerProviderStateMixin {
  late final AnimationController _ambientController;
  late final AnimationController _cardController;
  late final AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6200),
    )..repeat();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _ambientController.dispose();
    _cardController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _ObsidianPassBackground(
        controller: _ambientController,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxHeight < 690;
              final cardWidth = constraints.maxWidth
                  .clamp(300.0, compact ? 336.0 : 380.0)
                  .toDouble();
              final cardHeight = cardWidth * 0.58;

              return Padding(
                padding: EdgeInsets.fromLTRB(20, 18, 20, 18 + bottomInset),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Vault Pass',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: VaultXColors.porcelain,
                        fontSize: compact ? 27 : 32,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Private access for the daily reward elite',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: VaultXColors.porcelain.withValues(alpha: 0.58),
                        fontSize: 13,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    SizedBox(height: compact ? 14 : 22),
                    Align(
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: cardWidth,
                        height: cardHeight,
                        child: RepaintBoundary(
                          child: _FloatingVipCard(
                            cardController: _cardController,
                            shimmerController: _shimmerController,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: compact ? 16 : 24),
                    Expanded(child: _VipBenefitsPanel(compact: compact)),
                    SizedBox(height: compact ? 14 : 18),
                    const _PulsingPremiumCta(),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ObsidianPassBackground extends StatelessWidget {
  const _ObsidianPassBackground({
    required this.controller,
    required this.child,
  });

  final AnimationController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFF030303)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              final phase = controller.value * math.pi * 2;

              return Stack(
                fit: StackFit.expand,
                children: [
                  _GoldCloud(
                    alignment: Alignment(
                      -1.05 + math.sin(phase) * 0.12,
                      -0.92 + math.cos(phase * 0.7) * 0.08,
                    ),
                    size: 430,
                  ),
                  _GoldCloud(
                    alignment: Alignment(
                      1.02 + math.cos(phase * 0.82) * 0.1,
                      0.92 + math.sin(phase * 0.64) * 0.08,
                    ),
                    size: 520,
                  ),
                ],
              );
            },
          ),
          ClipRect(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 110, sigmaY: 110),
              child: const SizedBox.expand(),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

class _GoldCloud extends StatelessWidget {
  const _GoldCloud({required this.alignment, required this.size});

  final Alignment alignment;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              VaultXColors.premiumGold.withValues(alpha: 0.15),
              const Color(0xFFAA7C11).withValues(alpha: 0.055),
              Colors.transparent,
            ],
            stops: const [0, 0.42, 1],
          ),
        ),
      ),
    );
  }
}

class _FloatingVipCard extends StatelessWidget {
  const _FloatingVipCard({
    required this.cardController,
    required this.shimmerController,
  });

  final AnimationController cardController;
  final AnimationController shimmerController;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([cardController, shimmerController]),
      builder: (context, child) {
        final phase = cardController.value * math.pi * 2;
        final shimmerShift = -1.35 + shimmerController.value * 2.7;

        return Transform.translate(
          offset: Offset(0, math.sin(phase) * 8),
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX(0.08)
              ..rotateY(math.sin(phase * 0.62) * 0.18),
            child: ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (bounds) {
                return LinearGradient(
                  begin: Alignment(shimmerShift, -1),
                  end: Alignment(shimmerShift + 0.62, 1),
                  colors: [
                    Colors.transparent,
                    Colors.white.withValues(alpha: 0.46),
                    VaultXColors.premiumGold.withValues(alpha: 0.34),
                    Colors.transparent,
                  ],
                  stops: const [0, 0.44, 0.56, 1],
                ).createShader(bounds);
              },
              child: const CustomPaint(
                painter: _VipCardPainter(),
                child: SizedBox.expand(),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _VipCardPainter extends CustomPainter {
  const _VipCardPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = Radius.circular(size.width * 0.045);
    final card = RRect.fromRectAndRadius(rect.deflate(4), radius);

    canvas.drawRRect(
      card,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          const [Color(0xFF1A1711), Color(0xFF030303), Color(0xFF15110A)],
          [0, 0.48, 1],
        ),
    );

    canvas.drawRRect(
      card,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          [
            VaultXColors.paleGold.withValues(alpha: 0.72),
            VaultXColors.premiumGold.withValues(alpha: 0.46),
            const Color(0xFFAA7C11).withValues(alpha: 0.78),
          ],
          [0, 0.5, 1],
        ),
    );

    final brushedPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = Colors.white.withValues(alpha: 0.045);
    for (var i = 0; i < 18; i++) {
      final y = size.height * (0.14 + i * 0.043);
      canvas.drawLine(
        Offset(size.width * 0.08, y),
        Offset(size.width * 0.92, y + size.height * 0.018),
        brushedPaint,
      );
    }

    final chipRect = Rect.fromLTWH(
      size.width * 0.1,
      size.height * 0.24,
      size.width * 0.16,
      size.height * 0.17,
    );
    final chip = RRect.fromRectAndRadius(
      chipRect,
      Radius.circular(size.width * 0.018),
    );
    canvas.drawRRect(
      chip,
      Paint()
        ..shader = ui.Gradient.linear(
          chipRect.topLeft,
          chipRect.bottomRight,
          [
            VaultXColors.paleGold.withValues(alpha: 0.9),
            VaultXColors.premiumGold.withValues(alpha: 0.64),
            const Color(0xFFAA7C11).withValues(alpha: 0.8),
          ],
          [0, 0.52, 1],
        ),
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: 'VAULT PASS',
        style: GoogleFonts.inter(
          color: VaultXColors.paleGold.withValues(alpha: 0.9),
          fontSize: size.width * 0.078,
          fontWeight: FontWeight.w600,
          letterSpacing: 2.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width * 0.72);
    textPainter.paint(canvas, Offset(size.width * 0.1, size.height * 0.56));

    final tierPainter = TextPainter(
      text: TextSpan(
        text: 'OBSIDIAN MEMBER',
        style: GoogleFonts.inter(
          color: Colors.white.withValues(alpha: 0.56),
          fontSize: size.width * 0.031,
          fontWeight: FontWeight.w300,
          letterSpacing: 2.8,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width * 0.78);
    tierPainter.paint(canvas, Offset(size.width * 0.1, size.height * 0.76));

    final emblemCenter = Offset(size.width * 0.82, size.height * 0.31);
    final emblemPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = ui.Gradient.sweep(
        emblemCenter,
        [
          VaultXColors.premiumGold.withValues(alpha: 0.14),
          VaultXColors.paleGold.withValues(alpha: 0.82),
          const Color(0xFFAA7C11).withValues(alpha: 0.42),
          VaultXColors.premiumGold.withValues(alpha: 0.14),
        ],
        [0, 0.42, 0.72, 1],
      );
    canvas.drawCircle(emblemCenter, size.width * 0.08, emblemPaint);
    canvas.drawCircle(emblemCenter, size.width * 0.045, emblemPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _VipBenefitsPanel extends StatelessWidget {
  const _VipBenefitsPanel({required this.compact});

  final bool compact;

  static const _benefits = [
    'Sınırsız Günlük Kasa',
    '2X Kristal Çarpanı',
    'Özel Altın Temalar',
    'Sıfır Reklam',
  ];

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.02),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: VaultXColors.premiumGold.withValues(alpha: 0.18),
              width: 0.9,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              22,
              compact ? 12 : 24,
              22,
              compact ? 12 : 22,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'VIP Ayrıcalıkları',
                  style: GoogleFonts.inter(
                    color: VaultXColors.porcelain,
                    fontSize: compact ? 15.5 : 19,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.2,
                  ),
                ),
                SizedBox(height: compact ? 10 : 20),
                for (final benefit in _benefits) ...[
                  _VipBenefitRow(label: benefit, compact: compact),
                  if (benefit != _benefits.last)
                    SizedBox(height: compact ? 6 : 15),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VipBenefitRow extends StatelessWidget {
  const _VipBenefitRow({required this.label, required this.compact});

  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CustomPaint(
          size: Size.square(compact ? 21 : 28),
          painter: const _GoldCrownPainter(),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              color: VaultXColors.porcelain.withValues(alpha: 0.88),
              fontSize: compact ? 12.8 : 15,
              fontWeight: FontWeight.w300,
            ),
          ),
        ),
      ],
    );
  }
}

class _GoldCrownPainter extends CustomPainter {
  const _GoldCrownPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(
      center,
      size.shortestSide * 0.44,
      Paint()
        ..color = VaultXColors.premiumGold.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );

    final crown = Path()
      ..moveTo(size.width * 0.15, size.height * 0.68)
      ..lineTo(size.width * 0.22, size.height * 0.34)
      ..lineTo(size.width * 0.39, size.height * 0.54)
      ..lineTo(size.width * 0.5, size.height * 0.22)
      ..lineTo(size.width * 0.61, size.height * 0.54)
      ..lineTo(size.width * 0.78, size.height * 0.34)
      ..lineTo(size.width * 0.85, size.height * 0.68)
      ..close();

    canvas.drawPath(
      crown,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(size.width * 0.5, 0),
          Offset(size.width * 0.5, size.height),
          [
            VaultXColors.paleGold.withValues(alpha: 0.92),
            VaultXColors.premiumGold.withValues(alpha: 0.82),
            const Color(0xFFAA7C11).withValues(alpha: 0.86),
          ],
          [0, 0.5, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PulsingPremiumCta extends StatefulWidget {
  const _PulsingPremiumCta();

  @override
  State<_PulsingPremiumCta> createState() => _PulsingPremiumCtaState();
}

class _PulsingPremiumCtaState extends State<_PulsingPremiumCta> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: HapticFeedback.heavyImpact,
      child: SizedBox(
        height: 64,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child:
                  DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: VaultXColors.premiumGold.withValues(
                                alpha: 0.22,
                              ),
                              blurRadius: 28,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                      )
                      .animate(
                        onPlay: (controller) {
                          controller.repeat(reverse: true);
                        },
                      )
                      .scaleXY(
                        begin: 0.96,
                        end: 1.08,
                        duration: 1600.ms,
                        curve: Curves.easeInOutSine,
                      )
                      .fade(
                        begin: 0.44,
                        end: 0.82,
                        duration: 1600.ms,
                        curve: Curves.easeInOutSine,
                      ),
            ),
            AnimatedScale(
              scale: _pressed ? 0.96 : 1,
              duration: 110.ms,
              curve: Curves.easeOutCubic,
              child: Container(
                height: 58,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFAA7C11),
                      Color(0xFFB8860B),
                      Color(0xFFD4AF37),
                    ],
                  ),
                  border: Border.all(
                    color: VaultXColors.paleGold.withValues(alpha: 0.48),
                    width: 0.9,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Activate Vault Pass',
                  style: GoogleFonts.inter(
                    color: const Color(0xFF030303),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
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
