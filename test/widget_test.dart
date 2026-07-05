import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultx/core/theme/app_theme.dart';
import 'package:vaultx/features/auth/presentation/auth_welcome_screen.dart';
import 'package:vaultx/features/auth/presentation/login_screen.dart';
import 'package:vaultx/features/auth/presentation/register_screen.dart';
import 'package:vaultx/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:vaultx/features/collection/presentation/collection_screen.dart';
import 'package:vaultx/features/collection/presentation/widgets/holographic_card.dart';
import 'package:vaultx/features/dig/presentation/dig_screen.dart';
import 'package:vaultx/features/dig/presentation/widgets/crystal_core.dart';
import 'package:vaultx/features/home/presentation/home_screen.dart';
import 'package:vaultx/features/home/presentation/widgets/safe_cracker_dial.dart';
import 'package:vaultx/features/missions/presentation/missions_screen.dart';
import 'package:vaultx/features/missions/presentation/widgets/mission_cyber_card.dart';
import 'package:vaultx/features/premium/presentation/premium_screen.dart';
import 'package:vaultx/features/profile/presentation/profile_screen.dart';
import 'package:vaultx/features/profile/presentation/settings_screen.dart';
import 'package:vaultx/features/reward/presentation/reward_reveal_screen.dart';
import 'package:vaultx/main.dart';
import 'package:vaultx/shared/widgets/energy_capsule_modal.dart';

void main() {
  testWidgets('VaultX boots into the premium splash surface', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: VaultXApp()));
    await tester.pump();

    expect(find.text('VAULTX'), findsOneWidget);
    expect(find.text('Premium Daily Reward'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2500));
    await tester.pump(const Duration(milliseconds: 540));
    await tester.pump(const Duration(milliseconds: 760));

    expect(find.text('Open Your Daily Vault'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('Home dashboard renders the safe cracker surface', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: VaultXTheme.dark, home: const HomeScreen()),
    );
    await tester.pump();

    expect(find.text('Safe Cracker'), findsOneWidget);
    expect(find.text('Crystals'), findsOneWidget);
    expect(find.byType(SafeCrackerDial), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('Dig zone renders the crystal fracturer surface', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: VaultXTheme.dark, home: const DigScreen()),
    );
    await tester.pump();

    expect(find.text('Dig Zone'), findsOneWidget);
    expect(find.text('Crystal Fracturer'), findsOneWidget);
    expect(find.byType(CrystalCore), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('Reward reveal runs the odometer and exposes actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: VaultXTheme.dark, home: const RewardRevealScreen()),
    );
    await tester.pump();

    expect(find.text('LEGENDARY'), findsOneWidget);
    expect(find.text('Solar Vault Shard'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 320));
    await tester.pump(const Duration(milliseconds: 960));
    await tester.pump(const Duration(milliseconds: 520));
    await tester.pump();

    expect(find.text('+150'), findsOneWidget);
    expect(find.text('Add to Collection'), findsOneWidget);
    expect(find.text('Dig Again'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('Collection renders holographic artifact cards', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: VaultXTheme.dark, home: const CollectionScreen()),
    );
    await tester.pump();

    expect(find.text('Collection'), findsOneWidget);
    expect(find.text('Solar Vault Shard'), findsOneWidget);
    expect(find.byType(HolographicCard), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('Premium screen renders the Vault Pass invitation', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: VaultXTheme.dark, home: const PremiumScreen()),
    );
    await tester.pump();

    expect(find.text('Vault Pass'), findsOneWidget);
    expect(find.text('VIP Ayrıcalıkları'), findsOneWidget);
    expect(find.text('Activate Vault Pass'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('Auth welcome renders secure uplink actions', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: VaultXTheme.dark, home: const AuthWelcomeScreen()),
    );
    await tester.pump();

    expect(find.text('Secure Uplink'), findsOneWidget);
    expect(find.text('Enter Vault'), findsOneWidget);
    expect(find.text('Create Access'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('Login renders glowing auth fields', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: VaultXTheme.dark, home: const LoginScreen()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1400));

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.byType(AuthTextField), findsNWidgets(2));
    expect(find.text('Sign In'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('Register renders password strength visor', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: VaultXTheme.dark, home: const RegisterScreen()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1600));

    expect(find.text('Create Access'), findsOneWidget);
    expect(find.byType(AuthTextField), findsNWidgets(3));
    expect(find.byType(PasswordStrengthVisor), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('Missions renders cyber cards and claim controls', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: VaultXTheme.dark, home: const MissionsScreen()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1100));

    expect(find.text('Daily Missions'), findsOneWidget);
    expect(find.text('Command Center'), findsOneWidget);
    expect(find.byType(MissionCyberCard), findsWidgets);
    expect(find.text('Claim'), findsWidgets);
    expect(find.text('Energy Uplink'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('Energy capsule modal opens with sponsor uplink shell', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: VaultXTheme.dark, home: const _EnergyModalHarness()),
    );
    await tester.tap(find.text('Open Capsule'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 620));

    expect(
      find.text('Energy Depleted. Initiate Sponsor Uplink?'),
      findsOneWidget,
    );
    expect(find.text('+3 Dig Energy'), findsOneWidget);
    expect(find.text('Authorize'), findsOneWidget);
    expect(find.text('Abort'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('Profile renders holographic identity and stat grid', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: VaultXTheme.dark, home: const ProfileScreen()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.text('Vault Explorer'), findsOneWidget);
    expect(find.text('VIP Status'), findsOneWidget);
    expect(find.text('Vault Metrics'), findsOneWidget);
    expect(find.text('System Control'), findsOneWidget);
    expect(find.byType(HolographicIdCard), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });

  testWidgets('Settings renders cyber switches and danger actions', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: VaultXTheme.dark, home: const SettingsScreen()),
    );
    await tester.pump();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('System Control Panel'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.byType(CyberSwitch), findsNWidgets(4));
    expect(find.byType(DangerActionButton), findsNWidgets(2));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 20));
  });
}

class _EnergyModalHarness extends StatelessWidget {
  const _EnergyModalHarness();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VaultXColors.deepSpace,
      body: Center(
        child: GestureDetector(
          onTap: () => showEnergyCapsuleModal(context, energyReward: 3),
          child: const Text('Open Capsule'),
        ),
      ),
    );
  }
}
