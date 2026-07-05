import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/navy_gradient_background.dart';

class AuthWelcomeScreen extends StatelessWidget {
  const AuthWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: NavyGradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(22, 32, 22, 28 + bottomInset),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    MediaQuery.sizeOf(context).height -
                    MediaQuery.paddingOf(context).vertical -
                    60,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _SecureUplinkMark()
                      .animate()
                      .fadeIn(duration: 560.ms)
                      .scale(
                        begin: const Offset(0.86, 0.86),
                        end: const Offset(1, 1),
                        curve: Curves.easeOutBack,
                        duration: 680.ms,
                      ),
                  const SizedBox(height: 34),
                  Text(
                    'Secure Uplink',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: VaultXColors.porcelain,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                    ),
                  ).animate().fadeIn(delay: 160.ms).slideY(begin: 0.18, end: 0),
                  const SizedBox(height: 10),
                  Text(
                    'Authenticate into the private VaultX terminal.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      color: VaultXColors.porcelain.withValues(alpha: 0.62),
                      fontSize: 14,
                      fontWeight: FontWeight.w300,
                    ),
                  ).animate().fadeIn(delay: 280.ms).slideY(begin: 0.18, end: 0),
                  const SizedBox(height: 44),
                  _AuthGlassAction(
                    label: 'Enter Vault',
                    primary: true,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      context.go('/login');
                    },
                  ).animate().fadeIn(delay: 420.ms).slideY(begin: 0.22, end: 0),
                  const SizedBox(height: 14),
                  _AuthGlassAction(
                    label: 'Create Access',
                    primary: false,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      context.go('/register');
                    },
                  ).animate().fadeIn(delay: 560.ms).slideY(begin: 0.22, end: 0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SecureUplinkMark extends StatelessWidget {
  const _SecureUplinkMark();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RepaintBoundary(
        child:
            CustomPaint(
                  size: const Size.square(170),
                  painter: _SecureUplinkPainter(),
                )
                .animate(
                  onPlay: (controller) {
                    controller.repeat(reverse: true);
                  },
                )
                .moveY(
                  begin: -5,
                  end: 5,
                  duration: 3200.ms,
                  curve: Curves.easeInOutSine,
                ),
      ),
    );
  }
}

class _SecureUplinkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * 0.36;

    canvas.drawCircle(
      center,
      radius * 1.4,
      Paint()
        ..color = VaultXColors.deepNavy.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28),
    );

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = ui.Gradient.sweep(
        center,
        [
          VaultXColors.deepNavy.withValues(alpha: 0.24),
          VaultXColors.premiumGold.withValues(alpha: 0.86),
          Colors.white.withValues(alpha: 0.16),
          VaultXColors.deepNavy.withValues(alpha: 0.24),
        ],
        [0, 0.38, 0.54, 1],
      );
    canvas.drawCircle(center, radius, ringPaint);
    canvas.drawCircle(center, radius * 0.62, ringPaint);

    final lockPath = Path()
      ..moveTo(center.dx - radius * 0.42, center.dy - radius * 0.03)
      ..quadraticBezierTo(
        center.dx - radius * 0.36,
        center.dy - radius * 0.66,
        center.dx,
        center.dy - radius * 0.66,
      )
      ..quadraticBezierTo(
        center.dx + radius * 0.36,
        center.dy - radius * 0.66,
        center.dx + radius * 0.42,
        center.dy - radius * 0.03,
      )
      ..lineTo(center.dx + radius * 0.52, center.dy - radius * 0.03)
      ..lineTo(center.dx + radius * 0.52, center.dy + radius * 0.55)
      ..lineTo(center.dx - radius * 0.52, center.dy + radius * 0.55)
      ..lineTo(center.dx - radius * 0.52, center.dy - radius * 0.03)
      ..close();

    canvas.drawPath(
      lockPath,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(center.dx, center.dy - radius),
          Offset(center.dx, center.dy + radius),
          [
            Colors.white.withValues(alpha: 0.78),
            VaultXColors.premiumGold.withValues(alpha: 0.7),
            VaultXColors.deepNavy.withValues(alpha: 0.72),
          ],
          [0, 0.44, 1],
        ),
    );

    for (var i = 0; i < 10; i++) {
      final angle = i * math.pi * 2 / 10;
      final start =
          center + Offset(math.cos(angle), math.sin(angle)) * radius * 1.13;
      final end =
          center + Offset(math.cos(angle), math.sin(angle)) * radius * 1.28;
      canvas.drawLine(
        start,
        end,
        Paint()
          ..strokeWidth = 1.1
          ..strokeCap = StrokeCap.round
          ..color = VaultXColors.paleGold.withValues(alpha: 0.34),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AuthGlassAction extends StatefulWidget {
  const _AuthGlassAction({
    required this.label,
    required this.primary,
    required this.onTap,
  });

  final String label;
  final bool primary;
  final VoidCallback onTap;

  @override
  State<_AuthGlassAction> createState() => _AuthGlassActionState();
}

class _AuthGlassActionState extends State<_AuthGlassAction> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: 110.ms,
        curve: Curves.easeOutCubic,
        child: Container(
          height: 58,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: widget.primary
                ? const LinearGradient(
                    colors: [
                      Color(0xFF0B1B45),
                      Color(0xFF123A80),
                      Color(0xFF071125),
                    ],
                  )
                : LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: 0.045),
                      Colors.white.withValues(alpha: 0.016),
                    ],
                  ),
            border: Border.all(
              color: widget.primary
                  ? VaultXColors.premiumGold.withValues(alpha: 0.42)
                  : Colors.white.withValues(alpha: 0.1),
            ),
            boxShadow: widget.primary
                ? [
                    BoxShadow(
                      color: VaultXColors.premiumGold.withValues(alpha: 0.18),
                      blurRadius: 22,
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            widget.label,
            style: GoogleFonts.inter(
              color: VaultXColors.porcelain,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
