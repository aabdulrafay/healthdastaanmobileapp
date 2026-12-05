import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/config/app_config.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';

/// Consolidated Profile Hub displaying clinical account details, CNIC identity credentials,
/// privacy consent governance links, theme preferences, and session termination.
class ProfileTabScreen extends ConsumerWidget {
  const ProfileTabScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: Color(0xFFBA1A1A)),
            SizedBox(width: 10),
            Text('Sign Out'),
          ],
        ),
        content: const Text(
          'Are you sure you want to end your current session? All encrypted tokens will be cleared from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFBA1A1A),
            ),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Sign Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await ref.read(authControllerProvider.notifier).logout();
      if (context.mounted) {
        context.go('/auth/login');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final config = ref.watch(appConfigProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Open Menu',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(l10n.tabProfile),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: isDark ? const Color(0xFFABC7FE) : vitality.brandPrimary,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // Profile Hero Card
          if (authState is Authenticated) ...[
            ClinicalCard(
              telemetryState: ClinicalTelemetryState.cleared,
              onTap: () => context.push('/phr/profile'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ClinicalAvatarImage(
                        initials: authState.user.initials,
                        size: 60,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              authState.user.fullName,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              authState.user.email ?? authState.user.phoneNumber ?? 'ID: ${authState.user.id}',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.outline,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                if (authState.user.isDualRole) ...[
                                  const ClinicalStatusChip(
                                    label: 'PATIENT & DOCTOR',
                                    type: ClinicalChipType.review,
                                  ),
                                ] else if (authState.user.isPractitioner) ...[
                                  const ClinicalStatusChip(
                                    label: 'HEALTHCARE PRACTITIONER',
                                    type: ClinicalChipType.normal,
                                  ),
                                ] else ...[
                                  const ClinicalStatusChip(
                                    label: 'PATIENT',
                                    type: ClinicalChipType.normal,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                  if (authState.user.cnic != null &&
                      authState.user.cnic!.isNotEmpty) ...[
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'National ID (CNIC)',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                        Text(
                          authState.user.formattedCnic ?? authState.user.cnic!,
                          style: textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Patient Identity & Consent Management Shortcuts
            ClinicalCard(
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.person_pin_rounded, color: vitality.brandCyan),
                    title: const Text('Patient Demographics & CNIC', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('Manage full name, blood type, and Pakistani CNIC credentials'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/phr/profile'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.shield_outlined, color: vitality.brandEmerald),
                    title: const Text('Consent & Privacy Governance', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('Manage data sharing consents given to doctors and institutions'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/consent'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.history_rounded, color: vitality.brandPrimary),
                    title: const Text('Access Audit Trail', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('Inspect forensic transparency log of who accessed your records'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/consent/access-log'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.contact_emergency_outlined, color: vitality.brandAccent),
                    title: const Text('Emergency Contacts (ICE)', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text('Manage emergency contacts included in your FHIR profile'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/phr/contacts'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.translate_rounded, color: vitality.brandPrimary),
                    title: const Text('Language / زبان', style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(ref.watch(localeProvider).languageCode == 'ur' ? 'اردو (RTL)' : 'English (LTR)'),
                    trailing: SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'en', label: Text('EN')),
                        ButtonSegment(value: 'ur', label: Text('اردو')),
                      ],
                      selected: {ref.watch(localeProvider).languageCode},
                      onSelectionChanged: (sel) {
                        ref.read(localeProvider.notifier).locale = Locale(sel.first);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Role-Based Expansion: Doctor Portal vs Link Doctor Profile
            if (authState.user.isPractitioner) ...[
              ClinicalCard(
                telemetryState: ClinicalTelemetryState.cleared,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.verified_user_rounded,
                          color: vitality.brandEmerald,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Practitioner Clinical Portal',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: vitality.brandEmerald.withAlpha(30),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Active Privileges',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: vitality.brandEmerald,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Access longitudinal patient records, electronic prescriptions, and teleconsultation sessions.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              ClinicalCard(
                telemetryState: ClinicalTelemetryState.monitoring,
                onTap: () => context.push('/auth/register-practitioner'),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: vitality.brandPrimary.withAlpha(25),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.medical_services_outlined,
                        color: vitality.brandPrimary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Are you a Healthcare Provider?',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Link your medical license to unlock Doctor tools on your unified login.',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
              ),
            ],
          ] else ...[
            ClinicalCard(
              telemetryState: ClinicalTelemetryState.monitoring,
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person_outline_rounded,
                      size: 32,
                      color: colorScheme.outline,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Guest / Unauthenticated',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Sign in to sync medical records & telemetry.',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      minimumSize: const Size(80, 36),
                    ),
                    onPressed: () => context.push('/auth/login'),
                    child: const Text('Sign In'),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),

          // Theme Mode Selector Card
          ClinicalCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Theme Appearance',
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Select Clinical Vitality appearance mode',
                  style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                ),
                const SizedBox(height: 12),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Icons.light_mode_outlined, size: 18),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.dark_mode_outlined, size: 18),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                      icon: Icon(Icons.auto_mode_rounded, size: 18),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (selectedSet) {
                    ref.read(themeModeProvider.notifier).setTheme(selectedSet.first);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // System Status & Gateway Telemetry
          ClinicalCard(
            telemetryState: ClinicalTelemetryState.monitoring,
            onTap: () => context.push('/status'),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.monitor_heart_outlined, color: vitality.brandCyan, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.systemStatusTitle,
                        style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${config.environment.displayName} • ${config.apiBaseUrl}',
                        style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),

          // Logout Button if Authenticated
          if (authState is Authenticated) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: colorScheme.error,
                side: BorderSide(color: colorScheme.error.withAlpha(128)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text(
                'End Clinical Session (Sign Out)',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              onPressed: () => _confirmLogout(context, ref),
            ),
          ],
        ],
      ),
    );
  }
}
