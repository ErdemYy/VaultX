import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/navy_gradient_background.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  var _notifications = true;
  var _sounds = true;
  var _haptics = true;
  var _vaultLock = false;

  void _toggleNotifications(bool value) {
    HapticFeedback.lightImpact();
    setState(() => _notifications = value);
  }

  void _toggleSounds(bool value) {
    HapticFeedback.lightImpact();
    setState(() => _sounds = value);
  }

  void _toggleHaptics(bool value) {
    HapticFeedback.lightImpact();
    setState(() => _haptics = value);
  }

  void _toggleVaultLock(bool value) {
    HapticFeedback.lightImpact();
    setState(() => _vaultLock = value);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: NavyGradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(20, 18, 20, 28 + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SettingsHeader(onBack: () => context.go('/profile')),
                const SizedBox(height: 22),
                _SettingsGlassPanel(
                  title: 'System Control Panel',
                  subtitle: 'Device protocol and vault feedback',
                  children: [
                    _SettingsGlassRow(
                      title: 'Notifications',
                      subtitle: 'Daily vault and mission pings',
                      value: _notifications,
                      onChanged: _toggleNotifications,
                    ),
                    _SettingsGlassRow(
                      title: 'Sounds',
                      subtitle: 'Dial clicks and reward resonance',
                      value: _sounds,
                      onChanged: _toggleSounds,
                    ),
                    _SettingsGlassRow(
                      title: 'Haptic Layer',
                      subtitle: 'Mechanical feedback on precision actions',
                      value: _haptics,
                      onChanged: _toggleHaptics,
                    ),
                    _SettingsGlassRow(
                      title: 'Vault Lock',
                      subtitle: 'Require secure unlock after idle',
                      value: _vaultLock,
                      onChanged: _toggleVaultLock,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _DangerZone(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onBack,
          child: CustomPaint(
            painter: const _BackGlyphPainter(),
            child: const SizedBox.square(dimension: 46),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.headlineMedium?.copyWith(
                  color: VaultXColors.porcelain,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Luxury system console',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge?.copyWith(
                  color: VaultXColors.crystalBlue.withValues(alpha: 0.72),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsGlassPanel extends StatelessWidget {
  const _SettingsGlassPanel({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: CustomPaint(
          foregroundPainter: const _PanelBorderPainter(),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: const Color(0xFF070B14).withValues(alpha: 0.58),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    style: textTheme.titleLarge?.copyWith(
                      color: VaultXColors.porcelain,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: VaultXColors.porcelain.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsGlassRow extends StatelessWidget {
  const _SettingsGlassRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.white.withValues(alpha: 0.026),
                border: Border.all(
                  color: value
                      ? VaultXColors.deepNavy.withValues(alpha: 0.28)
                      : Colors.white.withValues(alpha: 0.07),
                ),
                boxShadow: value
                    ? [
                        BoxShadow(
                          color: VaultXColors.deepNavy.withValues(alpha: 0.18),
                          blurRadius: 20,
                          spreadRadius: -4,
                        ),
                      ]
                    : null,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              color: VaultXColors.porcelain,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelMedium?.copyWith(
                              color: VaultXColors.porcelain.withValues(
                                alpha: 0.52,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    CyberSwitch(value: value, onChanged: onChanged),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CyberSwitch extends StatelessWidget {
  const CyberSwitch({required this.value, required this.onChanged, super.key});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        width: 58,
        height: 32,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: value
                ? [
                    const Color(0xFF2563EB).withValues(alpha: 0.95),
                    VaultXColors.deepNavy.withValues(alpha: 0.86),
                  ]
                : [
                    const Color(0xFF111827).withValues(alpha: 0.9),
                    Colors.black.withValues(alpha: 0.82),
                  ],
          ),
          border: Border.all(
            color: value
                ? VaultXColors.crystalBlue.withValues(alpha: 0.42)
                : Colors.white.withValues(alpha: 0.1),
          ),
          boxShadow: value
              ? [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withValues(alpha: 0.42),
                    blurRadius: 18,
                    spreadRadius: -2,
                  ),
                ]
              : null,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value
                  ? VaultXColors.porcelain
                  : VaultXColors.porcelain.withValues(alpha: 0.42),
              boxShadow: [
                BoxShadow(
                  color: (value ? VaultXColors.crystalBlue : Colors.black)
                      .withValues(alpha: value ? 0.55 : 0.28),
                  blurRadius: value ? 12 : 8,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DangerZone extends StatelessWidget {
  const _DangerZone();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFF09090C).withValues(alpha: 0.58),
            border: Border.all(
              color: const Color(0xFFEF4444).withValues(alpha: 0.16),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFEF4444).withValues(alpha: 0.09),
                blurRadius: 24,
                spreadRadius: -6,
              ),
            ],
          ),
          child: const Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DangerTitle(),
                SizedBox(height: 13),
                DangerActionButton(label: 'Sign Out'),
                SizedBox(height: 10),
                DangerActionButton(label: 'Delete Account'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DangerTitle extends StatelessWidget {
  const _DangerTitle();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Danger Zone',
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        color: const Color(0xFFFFCACA),
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class DangerActionButton extends StatefulWidget {
  const DangerActionButton({required this.label, super.key});

  final String label;

  @override
  State<DangerActionButton> createState() => _DangerActionButtonState();
}

class _DangerActionButtonState extends State<DangerActionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _trigger() {
    HapticFeedback.mediumImpact();
    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _trigger,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final value = Curves.easeOutCubic.transform(_controller.value);

          return ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFF07080C).withValues(alpha: 0.74),
                border: Border.all(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                    blurRadius: 18,
                    spreadRadius: -5,
                  ),
                ],
              ),
              child: SizedBox(
                height: 50,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ShaderMask(
                        blendMode: BlendMode.srcATop,
                        shaderCallback: (rect) {
                          final x = -rect.width + rect.width * 2.2 * value;
                          return ui.Gradient.linear(
                            Offset(x, 0),
                            Offset(x + rect.width * 0.48, 0),
                            [
                              Colors.transparent,
                              const Color(0xFFEF4444).withValues(alpha: 0.72),
                              Colors.transparent,
                            ],
                            const [0, 0.5, 1],
                          );
                        },
                        child: ColoredBox(
                          color: Colors.white.withValues(
                            alpha: value == 0 ? 0 : 0.34,
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Text(
                        widget.label,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: const Color(0xFFFFCACA),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BackGlyphPainter extends CustomPainter {
  const _BackGlyphPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(
      center,
      size.width * 0.48,
      Paint()
        ..shader = ui.Gradient.radial(center, size.width * 0.5, [
          VaultXColors.deepNavy.withValues(alpha: 0.38),
          Colors.transparent,
        ]),
    );
    canvas.drawCircle(
      center,
      size.width * 0.38,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: 0.14),
    );
    final path = Path()
      ..moveTo(size.width * 0.58, size.height * 0.28)
      ..lineTo(size.width * 0.36, center.dy)
      ..lineTo(size.width * 0.58, size.height * 0.72);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = VaultXColors.porcelain.withValues(alpha: 0.82),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PanelBorderPainter extends CustomPainter {
  const _PanelBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = BorderRadius.circular(8).toRRect(rect.deflate(0.5));
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          [
            Colors.white.withValues(alpha: 0.16),
            VaultXColors.deepNavy.withValues(alpha: 0.16),
            Colors.white.withValues(alpha: 0.04),
          ],
          const [0, 0.52, 1],
        ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
