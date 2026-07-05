import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_theme.dart';

Future<bool?> showEnergyCapsuleModal(
  BuildContext context, {
  int energyReward = 3,
}) {
  return showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Abort Sponsor Uplink',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 560),
    pageBuilder: (context, animation, secondaryAnimation) {
      return EnergyCapsuleModal(energyReward: energyReward);
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final slide = Tween<Offset>(
        begin: const Offset(0, 0.09),
        end: Offset.zero,
      ).animate(curved);

      return AnimatedBuilder(
        animation: curved,
        builder: (context, _) {
          final blur = (1 - curved.value) * 10;

          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: slide,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
                child: child,
              ),
            ),
          );
        },
      );
    },
  );
}

class EnergyCapsuleModal extends StatefulWidget {
  const EnergyCapsuleModal({required this.energyReward, super.key});

  final int energyReward;

  @override
  State<EnergyCapsuleModal> createState() => _EnergyCapsuleModalState();
}

class _EnergyCapsuleModalState extends State<EnergyCapsuleModal>
    with TickerProviderStateMixin {
  late final AnimationController _scannerController;
  late final AnimationController _pulseController;
  late final AnimationController _shimmerController;
  var _authorizing = false;

  @override
  void initState() {
    super.initState();
    _scannerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..repeat(reverse: true);
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    _pulseController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  Future<void> _authorize() async {
    if (_authorizing) {
      return;
    }

    HapticFeedback.mediumImpact();
    setState(() => _authorizing = true);
    await _shimmerController.forward(from: 0);
    await Future<void>.delayed(const Duration(milliseconds: 110));

    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  void _abort() {
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = GoogleFonts.interTextTheme(Theme.of(context).textTheme);

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: ColoredBox(
                color: const Color(0xFF050608).withValues(alpha: 0.8),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: _EnergyGlassShell(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Energy Depleted. Initiate Sponsor Uplink?',
                            textAlign: TextAlign.center,
                            style: textTheme.titleLarge?.copyWith(
                              color: VaultXColors.porcelain,
                              fontWeight: FontWeight.w700,
                              height: 1.16,
                            ),
                          ),
                          const SizedBox(height: 20),
                          RepaintBoundary(
                            child: Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.001)
                                ..rotateX(-0.18)
                                ..rotateY(0.28),
                              child: AnimatedBuilder(
                                animation: _scannerController,
                                builder: (context, child) {
                                  return CustomPaint(
                                    painter: _EnergyCorePainter(
                                      scanner: _scannerController.value,
                                    ),
                                    child: const SizedBox(
                                      width: 190,
                                      height: 216,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          _EnergyRewardBadge(
                            label: '+${widget.energyReward} Dig Energy',
                          ),
                          const SizedBox(height: 24),
                          _AuthorizeButton(
                            authorizing: _authorizing,
                            pulse: _pulseController,
                            shimmer: _shimmerController,
                            onTap: _authorize,
                          ),
                          const SizedBox(height: 12),
                          _AbortButton(onTap: _abort),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EnergyGlassShell extends StatelessWidget {
  const _EnergyGlassShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 30, sigmaY: 30),
        child: CustomPaint(
          foregroundPainter: const _EnergyCapsuleBorderPainter(),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: const Color(0xFF070B12).withValues(alpha: 0.68),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFDC2626).withValues(alpha: 0.12),
                  blurRadius: 36,
                  spreadRadius: -4,
                ),
                BoxShadow(
                  color: VaultXColors.deepNavy.withValues(alpha: 0.28),
                  blurRadius: 48,
                  spreadRadius: -10,
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _EnergyRewardBadge extends StatelessWidget {
  const _EnergyRewardBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            VaultXColors.premiumGold.withValues(alpha: 0.28),
            const Color(0xFFAA7C11).withValues(alpha: 0.18),
          ],
        ),
        border: Border.all(
          color: VaultXColors.premiumGold.withValues(alpha: 0.42),
        ),
        boxShadow: [
          BoxShadow(
            color: VaultXColors.premiumGold.withValues(alpha: 0.24),
            blurRadius: 22,
            spreadRadius: -2,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: VaultXColors.paleGold,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _AuthorizeButton extends StatelessWidget {
  const _AuthorizeButton({
    required this.authorizing,
    required this.pulse,
    required this.shimmer,
    required this.onTap,
  });

  final bool authorizing;
  final Animation<double> pulse;
  final Animation<double> shimmer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([pulse, shimmer]),
        builder: (context, child) {
          final pulseValue = Curves.easeInOutSine.transform(pulse.value);
          final shimmerValue = shimmer.value;

          return Transform.scale(
            scale: authorizing ? 0.985 : 1,
            child: Container(
              height: 58,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    VaultXColors.deepNavy,
                    const Color(0xFF071327),
                    const Color(0xFF0B1F44),
                  ],
                ),
                border: Border.all(
                  color: VaultXColors.crystalBlue.withValues(alpha: 0.32),
                ),
                boxShadow: [
                  BoxShadow(
                    color: VaultXColors.deepNavy.withValues(
                      alpha: 0.26 + pulseValue * 0.22,
                    ),
                    blurRadius: 26 + pulseValue * 16,
                    spreadRadius: pulseValue * 1.8,
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  if (authorizing)
                    Positioned.fill(
                      child: FractionalTranslation(
                        translation: Offset(-1.15 + shimmerValue * 2.4, 0),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                              colors: [
                                Colors.transparent,
                                Colors.white.withValues(alpha: 0.42),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  Center(
                    child: Text(
                      'Authorize',
                      style: GoogleFonts.inter(
                        color: VaultXColors.porcelain,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AbortButton extends StatelessWidget {
  const _AbortButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Colors.white.withValues(alpha: 0.025),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
            ),
            child: SizedBox(
              height: 48,
              width: double.infinity,
              child: Center(
                child: Text(
                  'Abort',
                  style: GoogleFonts.inter(
                    color: VaultXColors.porcelain.withValues(alpha: 0.72),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EnergyCapsuleBorderPainter extends CustomPainter {
  const _EnergyCapsuleBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = BorderRadius.circular(8).toRRect(rect.deflate(0.5));

    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          [
            const Color(0xFFDC2626).withValues(alpha: 0.38),
            VaultXColors.deepNavy.withValues(alpha: 0.3),
            VaultXColors.crystalBlue.withValues(alpha: 0.1),
          ],
          [0, 0.56, 1],
        ),
    );

    canvas.drawRRect(
      rrect.inflate(2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = VaultXColors.deepNavy.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _EnergyCorePainter extends CustomPainter {
  const _EnergyCorePainter({required this.scanner});

  final double scanner;

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final topY = size.height * 0.12;
    final bottomY = size.height * 0.84;
    final width = size.width * 0.54;
    final bodyRect = Rect.fromCenter(
      center: Offset(centerX, (topY + bottomY) / 2),
      width: width,
      height: bottomY - topY,
    );
    final bodyRRect = RRect.fromRectAndRadius(
      bodyRect,
      const Radius.circular(22),
    );

    final auraPaint = Paint()
      ..shader = ui.Gradient.radial(
        Offset(centerX, size.height * 0.5),
        size.width * 0.55,
        [
          const Color(0xFF10B981).withValues(alpha: 0.18),
          VaultXColors.deepNavy.withValues(alpha: 0.08),
          Colors.transparent,
        ],
        [0, 0.58, 1],
      );
    canvas.drawCircle(
      Offset(centerX, size.height * 0.5),
      size.width * 0.58,
      auraPaint,
    );

    canvas.drawRRect(
      bodyRRect,
      Paint()
        ..shader = ui.Gradient.linear(
          bodyRect.topLeft,
          bodyRect.bottomRight,
          [
            Colors.white.withValues(alpha: 0.12),
            VaultXColors.deepNavy.withValues(alpha: 0.22),
            Colors.black.withValues(alpha: 0.3),
          ],
          [0, 0.52, 1],
        ),
    );

    canvas.drawRRect(
      bodyRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..shader = ui.Gradient.linear(
          bodyRect.topLeft,
          bodyRect.topRight,
          [
            const Color(0xFF10B981).withValues(alpha: 0.72),
            VaultXColors.crystalBlue.withValues(alpha: 0.62),
            Colors.white.withValues(alpha: 0.16),
          ],
          [0, 0.58, 1],
        ),
    );

    final topOval = Rect.fromCenter(
      center: Offset(centerX, topY),
      width: width,
      height: size.height * 0.15,
    );
    final bottomOval = Rect.fromCenter(
      center: Offset(centerX, bottomY),
      width: width,
      height: size.height * 0.14,
    );

    canvas.drawOval(
      topOval,
      Paint()
        ..shader = ui.Gradient.linear(topOval.topLeft, topOval.bottomRight, [
          VaultXColors.crystalBlue.withValues(alpha: 0.52),
          const Color(0xFF10B981).withValues(alpha: 0.16),
        ]),
    );
    canvas.drawOval(
      bottomOval,
      Paint()..color = Colors.black.withValues(alpha: 0.34),
    );

    for (var i = 0; i < 4; i++) {
      final y = ui.lerpDouble(topY + 26, bottomY - 26, i / 3)!;
      canvas.drawLine(
        Offset(bodyRect.left + 12, y),
        Offset(bodyRect.right - 12, y),
        Paint()
          ..strokeWidth = 0.8
          ..color = Colors.white.withValues(alpha: 0.075),
      );
    }

    final scannerY = ui.lerpDouble(topY + 18, bottomY - 18, scanner)!;
    final scannerRect = Rect.fromLTWH(
      bodyRect.left - 10,
      scannerY - 9,
      bodyRect.width + 20,
      18,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(scannerRect, const Radius.circular(9)),
      Paint()
        ..shader = ui.Gradient.linear(
          scannerRect.centerLeft,
          scannerRect.centerRight,
          [
            Colors.transparent,
            const Color(0xFF10B981).withValues(alpha: 0.44),
            VaultXColors.crystalBlue.withValues(alpha: 0.52),
            Colors.transparent,
          ],
          [0, 0.38, 0.62, 1],
        )
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    canvas.drawLine(
      Offset(scannerRect.left, scannerY),
      Offset(scannerRect.right, scannerY),
      Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 2.2
        ..shader = ui.Gradient.linear(
          scannerRect.centerLeft,
          scannerRect.centerRight,
          [
            Colors.transparent,
            Colors.white.withValues(alpha: 0.95),
            const Color(0xFF10B981).withValues(alpha: 0.82),
            Colors.transparent,
          ],
          [0, 0.44, 0.62, 1],
        ),
    );

    final capPath = Path()
      ..moveTo(centerX - width * 0.32, topY - 28)
      ..lineTo(centerX + width * 0.32, topY - 28)
      ..lineTo(centerX + width * 0.2, topY - 12)
      ..lineTo(centerX - width * 0.2, topY - 12)
      ..close();
    canvas.drawPath(
      capPath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(centerX - width * 0.3, topY - 28),
          Offset(centerX + width * 0.3, topY - 12),
          [
            VaultXColors.premiumGold.withValues(alpha: 0.7),
            const Color(0xFFAA7C11).withValues(alpha: 0.28),
          ],
        ),
    );

    for (var i = 0; i < 12; i++) {
      final angle = math.pi * 2 * i / 12;
      final origin = Offset(centerX, size.height * 0.5);
      final start = origin + Offset(math.cos(angle), math.sin(angle)) * 72;
      final end = origin + Offset(math.cos(angle), math.sin(angle)) * 82;
      canvas.drawLine(
        start,
        end,
        Paint()
          ..strokeWidth = 1
          ..color = VaultXColors.crystalBlue.withValues(alpha: 0.18),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EnergyCorePainter oldDelegate) {
    return scanner != oldDelegate.scanner;
  }
}
