import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/navy_gradient_background.dart';
import 'widgets/auth_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _error;
  var _submitting = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (!email.contains('@')) {
      setState(() => _error = 'Enter a valid secure email.');
      HapticFeedback.selectionClick();
      return;
    }
    if (password.length < 6) {
      setState(() => _error = 'Access key must be at least 6 characters.');
      HapticFeedback.selectionClick();
      return;
    }

    setState(() {
      _error = null;
      _submitting = true;
    });
    HapticFeedback.lightImpact();
    await Future<void>.delayed(const Duration(milliseconds: 1150));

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
            padding: EdgeInsets.fromLTRB(22, 28, 22, 28 + bottomInset),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    MediaQuery.sizeOf(context).height -
                    MediaQuery.paddingOf(context).vertical -
                    56,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children:
                    [
                          _AuthHeader(
                            eyebrow: 'SECURE UPLINK',
                            title: 'Welcome Back',
                            body: 'Enter your encrypted VaultX access channel.',
                          ),
                          const SizedBox(height: 24),
                          PremiumGlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                AuthTextField(
                                  controller: _emailController,
                                  label: 'EMAIL',
                                  hint: 'operator@vaultx.app',
                                  icon: Icons.alternate_email_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                ),
                                const SizedBox(height: 14),
                                AuthTextField(
                                  controller: _passwordController,
                                  label: 'ACCESS KEY',
                                  hint: '••••••••',
                                  icon: Icons.key_rounded,
                                  obscureText: true,
                                  textInputAction: TextInputAction.done,
                                ),
                                if (_error != null) ...[
                                  const SizedBox(height: 12),
                                  AuthDangerChip(message: _error!),
                                ],
                                const SizedBox(height: 18),
                                AuthSubmitButton(
                                  label: 'Sign In',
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
                          const SizedBox(height: 20),
                          _AuthSwitchLine(
                            lead: 'No private key yet?',
                            action: 'Create Access',
                            onTap: () => context.go('/register'),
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

class _AuthHeader extends StatelessWidget {
  const _AuthHeader({
    required this.eyebrow,
    required this.title,
    required this.body,
  });

  final String eyebrow;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          eyebrow,
          style: GoogleFonts.inter(
            color: VaultXColors.premiumGold.withValues(alpha: 0.82),
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.4,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            color: VaultXColors.porcelain,
            fontSize: 30,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          body,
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

class _AuthSwitchLine extends StatelessWidget {
  const _AuthSwitchLine({
    required this.lead,
    required this.action,
    required this.onTap,
  });

  final String lead;
  final String action;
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
            lead,
            style: GoogleFonts.inter(
              color: VaultXColors.porcelain.withValues(alpha: 0.54),
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            action,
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
