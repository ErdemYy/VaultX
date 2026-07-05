import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_theme.dart';

class AuthTextField extends StatefulWidget {
  const AuthTextField({
    required this.controller,
    required this.label,
    required this.icon,
    super.key,
    this.hint,
    this.keyboardType,
    this.obscureText = false,
    this.onChanged,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  late final FocusNode _focusNode;
  String _lastValue = '';

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(_handleFocusChanged);
    widget.controller.addListener(_handleControllerChanged);
    _lastValue = widget.controller.text;
  }

  @override
  void didUpdateWidget(covariant AuthTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);
      widget.controller.addListener(_handleControllerChanged);
      _lastValue = widget.controller.text;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    _focusNode
      ..removeListener(_handleFocusChanged)
      ..dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    setState(() {});
  }

  void _handleControllerChanged() {
    final current = widget.controller.text;
    if (current == _lastValue) {
      return;
    }

    _lastValue = current;
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    final focused = _focusNode.hasFocus;
    final accent = focused ? VaultXColors.electricNavy : Colors.white10;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _focusNode.requestFocus(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        height: 58,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: focused
              ? const Color(0xFF080B14).withValues(alpha: 0.95)
              : const Color(0xFF030303),
          border: Border.all(
            color: focused ? accent.withValues(alpha: 0.9) : Colors.white10,
            width: focused ? 1.1 : 0.75,
          ),
          boxShadow: focused
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.36),
                    blurRadius: 22,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Icon(
                    widget.icon,
                    size: 20,
                    color: focused
                        ? VaultXColors.paleGold
                        : VaultXColors.porcelain.withValues(alpha: 0.38),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.label,
                          style: GoogleFonts.inter(
                            color: focused
                                ? VaultXColors.paleGold.withValues(alpha: 0.82)
                                : VaultXColors.porcelain.withValues(
                                    alpha: 0.44,
                                  ),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Stack(
                          children: [
                            if (widget.controller.text.isEmpty &&
                                widget.hint != null)
                              Text(
                                widget.hint!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(
                                  color: VaultXColors.porcelain.withValues(
                                    alpha: 0.28,
                                  ),
                                  fontSize: 15,
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                            EditableText(
                              controller: widget.controller,
                              focusNode: _focusNode,
                              obscureText: widget.obscureText,
                              keyboardType: widget.keyboardType,
                              textInputAction: widget.textInputAction,
                              onChanged: (value) {
                                setState(() {});
                                widget.onChanged?.call(value);
                              },
                              cursorColor: VaultXColors.premiumGold,
                              backgroundCursorColor: VaultXColors.deepNavy,
                              style: GoogleFonts.inter(
                                color: VaultXColors.porcelain,
                                fontSize: 15,
                                fontWeight: FontWeight.w400,
                              ),
                              selectionColor: VaultXColors.deepNavy.withValues(
                                alpha: 0.36,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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

class PremiumGlassCard extends StatelessWidget {
  const PremiumGlassCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(22),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 25, sigmaY: 25),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0C).withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: VaultXColors.electricNavy.withValues(alpha: 0.28),
              width: 0.85,
            ),
            boxShadow: [
              BoxShadow(
                color: VaultXColors.deepNavy.withValues(alpha: 0.18),
                blurRadius: 32,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class AuthDangerChip extends StatelessWidget {
  const AuthDangerChip({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF5B1116).withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFFFF5B6A).withValues(alpha: 0.32),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: Color(0xFFFF7D88),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: GoogleFonts.inter(
                      color: const Color(0xFFFFC6CB),
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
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

class AuthSubmitButton extends StatefulWidget {
  const AuthSubmitButton({
    required this.label,
    required this.isLoading,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool isLoading;
  final VoidCallback onTap;

  @override
  State<AuthSubmitButton> createState() => _AuthSubmitButtonState();
}

class _AuthSubmitButtonState extends State<AuthSubmitButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanController;
  var _pressed = false;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 960),
    );
  }

  @override
  void didUpdateWidget(covariant AuthSubmitButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading && !_scanController.isAnimating) {
      _scanController.repeat();
    } else if (!widget.isLoading && _scanController.isAnimating) {
      _scanController.stop();
    }
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.isLoading
          ? null
          : (_) => setState(() => _pressed = true),
      onTapCancel: widget.isLoading
          ? null
          : () => setState(() => _pressed = false),
      onTapUp: widget.isLoading
          ? null
          : (_) => setState(() => _pressed = false),
      onTap: widget.isLoading ? null : widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF071125),
                  Color(0xFF123A80),
                  Color(0xFF0B1B45),
                ],
              ),
              border: Border.all(
                color: VaultXColors.premiumGold.withValues(alpha: 0.42),
              ),
              boxShadow: [
                BoxShadow(
                  color: VaultXColors.deepNavy.withValues(alpha: 0.32),
                  blurRadius: 24,
                ),
              ],
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (widget.isLoading)
                  AnimatedBuilder(
                    animation: _scanController,
                    builder: (context, child) {
                      final shift = 1.4 - _scanController.value * 2.8;
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment(shift, 0),
                            end: Alignment(shift + 0.48, 0),
                            colors: [
                              Colors.transparent,
                              Colors.white.withValues(alpha: 0.42),
                              VaultXColors.premiumGold.withValues(alpha: 0.24),
                              Colors.transparent,
                            ],
                            stops: const [0, 0.42, 0.55, 1],
                          ),
                        ),
                      );
                    },
                  ),
                Center(
                  child: AnimatedOpacity(
                    opacity: widget.isLoading ? 0 : 1,
                    duration: const Duration(milliseconds: 120),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GoogleGlassButton extends StatefulWidget {
  const GoogleGlassButton({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  State<GoogleGlassButton> createState() => _GoogleGlassButtonState();
}

class _GoogleGlassButtonState extends State<GoogleGlassButton> {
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
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOutCubic,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.white.withValues(alpha: 0.035),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                boxShadow: [
                  BoxShadow(
                    color: VaultXColors.premiumGold.withValues(alpha: 0.11),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'G',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Continue with Google',
                    style: GoogleFonts.inter(
                      color: VaultXColors.porcelain.withValues(alpha: 0.88),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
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

class PasswordStrengthVisor extends StatelessWidget {
  const PasswordStrengthVisor({required this.strength, super.key});

  final double strength;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: strength.clamp(0, 1).toDouble()),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return CustomPaint(
          size: const Size.fromHeight(12),
          painter: _PasswordStrengthPainter(progress: value),
        );
      },
    );
  }
}

class _PasswordStrengthPainter extends CustomPainter {
  const _PasswordStrengthPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width, y),
      Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.08),
    );

    final color = progress < 0.5
        ? Color.lerp(
            const Color(0xFFFF4058),
            const Color(0xFFF59E0B),
            progress / 0.5,
          )!
        : Color.lerp(
            const Color(0xFFF59E0B),
            const Color(0xFF39FF88),
            (progress - 0.5) / 0.5,
          )!;

    canvas.drawLine(
      Offset(0, y),
      Offset(size.width * progress, y),
      Paint()
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..color = color
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2),
    );
  }

  @override
  bool shouldRepaint(covariant _PasswordStrengthPainter oldDelegate) {
    return progress != oldDelegate.progress;
  }
}
