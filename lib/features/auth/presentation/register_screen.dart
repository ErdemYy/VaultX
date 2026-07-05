import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/navy_gradient_background.dart';
import 'widgets/auth_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String? _error;
  var _submitting = false;
  var _strength = 0.0;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _updateStrength(String value) {
    var score = 0.0;
    if (value.length >= 6) {
      score += 0.28;
    }
    if (value.length >= 10) {
      score += 0.22;
    }
    if (RegExp('[A-Z]').hasMatch(value)) {
      score += 0.18;
    }
    if (RegExp('[0-9]').hasMatch(value)) {
      score += 0.16;
    }
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(value)) {
      score += 0.16;
    }

    setState(() => _strength = score.clamp(0, 1).toDouble());
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (!email.contains('@')) {
      setState(() => _error = 'Enter a valid invite email.');
      HapticFeedback.selectionClick();
      return;
    }
    if (_strength < 0.55) {
      setState(() => _error = 'Strength visor needs a stronger access key.');
      HapticFeedback.selectionClick();
      return;
    }
    if (password != confirm) {
      setState(() => _error = 'Access keys do not match.');
      HapticFeedback.selectionClick();
      return;
    }

    setState(() {
      _error = null;
      _submitting = true;
    });
    HapticFeedback.lightImpact();
    await Future<void>.delayed(const Duration(milliseconds: 1200));

    if (!mounted) {
      return;
    }

    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: NavyGradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(22, 24, 22, 28 + bottomInset),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    MediaQuery.sizeOf(context).height -
                    MediaQuery.paddingOf(context).vertical -
                    52,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children:
                    [
                          _RegisterHeader(),
                          const SizedBox(height: 22),
                          PremiumGlassCard(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AuthTextField(
                                  controller: _emailController,
                                  label: 'INVITE EMAIL',
                                  hint: 'founder@vaultx.app',
                                  icon: Icons.alternate_email_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 13),
                                AuthTextField(
                                  controller: _passwordController,
                                  label: 'CREATE ACCESS KEY',
                                  hint: 'minimum 10 glyphs',
                                  icon: Icons.enhanced_encryption_rounded,
                                  obscureText: true,
                                  onChanged: _updateStrength,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 9),
                                PasswordStrengthVisor(strength: _strength),
                                const SizedBox(height: 13),
                                AuthTextField(
                                  controller: _confirmController,
                                  label: 'CONFIRM ACCESS KEY',
                                  hint: 'repeat secure key',
                                  icon: Icons.verified_user_rounded,
                                  obscureText: true,
                                  textInputAction: TextInputAction.done,
                                ),
                                if (_error != null) ...[
                                  const SizedBox(height: 12),
                                  AuthDangerChip(message: _error!),
                                ],
                                const SizedBox(height: 18),
                                AuthSubmitButton(
                                  label: 'Create Secure Account',
                                  isLoading: _submitting,
                                  onTap: _submit,
                                ),
                                const SizedBox(height: 12),
                                GoogleGlassButton(
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          _RegisterSwitchLine(
                            onTap: () => context.go('/login'),
                          ),
                        ]
                        .animate(interval: 200.ms)
                        .fadeIn(duration: 520.ms, curve: Curves.easeOutCubic)
                        .slideY(
                          begin: 0.18,
                          end: 0,
                          duration: 520.ms,
                          curve: Curves.easeOutCubic,
                        ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RegisterHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          'PRIVATE TERMINAL',
          style: GoogleFonts.inter(
            color: VaultXColors.premiumGold.withValues(alpha: 0.82),
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.4,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Create Access',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            color: VaultXColors.porcelain,
            fontSize: 30,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Register a new encrypted identity for VaultX.',
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            color: VaultXColors.porcelain.withValues(alpha: 0.62),
            fontSize: 13,
            fontWeight: FontWeight.w300,
          ),
        ),
      ],
    );
  }
}

class _RegisterSwitchLine extends StatelessWidget {
  const _RegisterSwitchLine({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Already cleared?',
            style: GoogleFonts.inter(
              color: VaultXColors.porcelain.withValues(alpha: 0.54),
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            'Sign In',
            style: GoogleFonts.inter(
              color: VaultXColors.paleGold.withValues(alpha: 0.88),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
