import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/constants/app_assets.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

/// HCI-focused Left Navigation Drawer for HealthDastaan.
/// Implements role-based items, active item highlighting, accessibility targets (>=48dp),
/// light/dark mode support, and error-preventative sign-out confirmation.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: Color(0xFFBA1A1A)),
            SizedBox(width: 10),
            Text('End Session'),
          ],
        ),
        content: const Text(
          'Are you sure you want to sign out? All cached encrypted session tokens will be purged.',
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
      Navigator.of(context).pop(); // Close drawer
      await ref.read(authControllerProvider.notifier).logout();
      if (context.mounted) {
        context.go('/auth/login');
      }
    }
  }

  void _navigateTo(BuildContext context, String location) {
    Navigator.of(context).pop(); // Close drawer
    final currentLoc = GoRouterState.of(context).matchedLocation;
    if (currentLoc != location) {
      context.go(location);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    final authState = ref.watch(authControllerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final currentLocale = ref.watch(localeProvider);

    final currentLocation = GoRouterState.of(context).matchedLocation;
    final user = authState is Authenticated ? authState.user : null;

    return Drawer(
      backgroundColor: colorScheme.surface,
      width: 300,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // -----------------------------------------------------------------
            // 1. HEADER SECTION (User Avatar, Name, Role Badge)
            // -----------------------------------------------------------------
            InkWell(
              onTap: () => _navigateTo(context, '/profile'),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF111C2A), const Color(0xFF162436)]
                        : [const Color(0xFF002654), const Color(0xFF0B3C78)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        // Avatar
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            gradient: vitality.brandGradient,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: Center(
                            child: user != null
                                ? Text(
                                    user.initials,
                                    style: textTheme.titleMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  )
                                : const Icon(
                                    Icons.person_rounded,
                                    color: Colors.white,
                                    size: 28,
                                  ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.fullName ?? 'Guest User',
                                style: textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user?.email ?? user?.phoneNumber ?? 'Sign in for full access',
                                style: textTheme.bodySmall?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Role Badge
                    Wrap(
                      spacing: 6,
                      children: [
                        if (user?.isDualRole ?? false)
                          const ClinicalStatusChip(
                            label: 'PATIENT & DOCTOR',
                            type: ClinicalChipType.review,
                          )
                        else if (user?.isPractitioner ?? false)
                          const ClinicalStatusChip(
                            label: 'HEALTHCARE PRACTITIONER',
                            type: ClinicalChipType.normal,
                          )
                        else if (user?.isPatient ?? false)
                          const ClinicalStatusChip(
                            label: 'PATIENT',
                            type: ClinicalChipType.normal,
                          )
                        else
                          const ClinicalStatusChip(
                            label: 'GUEST',
                            type: ClinicalChipType.review,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // -----------------------------------------------------------------
            // 2. MAIN MENU ITEMS (HCI Grouped & Role-Based)
            // -----------------------------------------------------------------
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                children: [
                  _SectionHeader(title: l10n.tabBookOfLife.toUpperCase()),
                  _DrawerMenuItem(
                    icon: Icons.home_rounded,
                    label: l10n.tabHome,
                    isSelected: currentLocation == '/home',
                    onTap: () => _navigateTo(context, '/home'),
                  ),
                  _DrawerMenuItem(
                    icon: Icons.auto_stories_rounded,
                    label: l10n.tabBookOfLife,
                    isSelected: currentLocation == '/book-of-life',
                    onTap: () => _navigateTo(context, '/book-of-life'),
                  ),
                  _DrawerMenuItem(
                    icon: Icons.monitor_heart_rounded,
                    label: l10n.vitalsTitle,
                    isSelected: currentLocation.startsWith('/phr/observations'),
                    onTap: () => _navigateTo(context, '/phr/observations'),
                  ),
                  _DrawerMenuItem(
                    icon: Icons.healing_rounded,
                    label: l10n.conditionsTitle,
                    isSelected: currentLocation.startsWith('/phr/conditions'),
                    onTap: () => _navigateTo(context, '/phr/conditions'),
                  ),
                  _DrawerMenuItem(
                    icon: Icons.folder_open_rounded,
                    label: l10n.documentsTitle,
                    isSelected: currentLocation.startsWith('/phr/documents'),
                    onTap: () => _navigateTo(context, '/phr/documents'),
                  ),
                  _DrawerMenuItem(
                    icon: Icons.psychology_rounded,
                    label: l10n.tabMentalHealth,
                    isSelected: currentLocation == '/mental-health',
                    onTap: () => _navigateTo(context, '/mental-health'),
                  ),
                  _DrawerMenuItem(
                    icon: Icons.medical_services_rounded,
                    label: l10n.tabDoctors,
                    isSelected: currentLocation == '/doctors',
                    onTap: () => _navigateTo(context, '/doctors'),
                  ),
                  _DrawerMenuItem(
                    icon: Icons.shield_outlined,
                    label: 'Consent & Privacy',
                    isSelected: currentLocation.startsWith('/consent'),
                    onTap: () => _navigateTo(context, '/consent'),
                  ),

                  // Practitioner Section
                  if (user?.isPractitioner ?? false) ...[
                    const Divider(height: 24),
                    const _SectionHeader(title: 'PRACTITIONER PORTAL'),
                    _DrawerMenuItem(
                      icon: Icons.verified_user_rounded,
                      label: 'Doctor Privileges',
                      isSelected: currentLocation == '/profile',
                      onTap: () => _navigateTo(context, '/profile'),
                    ),
                  ],

                  const Divider(height: 24),
                  const _SectionHeader(title: 'PREFERENCES & SYSTEM'),
                  _DrawerMenuItem(
                    icon: Icons.person_rounded,
                    label: l10n.tabProfile,
                    isSelected: currentLocation == '/profile',
                    onTap: () => _navigateTo(context, '/profile'),
                  ),
                  _DrawerMenuItem(
                    icon: Icons.monitor_heart_outlined,
                    label: l10n.systemStatusTitle,
                    isSelected: currentLocation == '/status',
                    onTap: () => _navigateTo(context, '/status'),
                  ),

                  // Theme Mode Switch Item
                  ListTile(
                    minTileHeight: 48,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: Icon(
                      isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                      color: isDark ? const Color(0xFFABC7FE) : vitality.brandPrimary,
                      size: 22,
                    ),
                    title: Text(
                      isDark ? 'Light Mode' : 'Dark Mode',
                      style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    trailing: Switch(
                      value: isDark,
                      activeThumbColor: vitality.brandCyan,
                      onChanged: (_) {
                        ref.read(themeModeProvider.notifier).toggleTheme();
                      },
                    ),
                  ),

                  // Language Switch Item
                  ListTile(
                    minTileHeight: 48,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    leading: Icon(Icons.language_rounded, color: vitality.brandCyan, size: 22),
                    title: Text(
                      l10n.languageLabel,
                      style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    trailing: DropdownButton<AppLanguage>(
                      underline: const SizedBox.shrink(),
                      value: AppLanguage.fromLocale(currentLocale),
                      onChanged: (lang) {
                        if (lang != null) {
                          ref.read(localeProvider.notifier).language = lang;
                        }
                      },
                      items: const [
                        DropdownMenuItem(value: AppLanguage.english, child: Text('EN')),
                        DropdownMenuItem(value: AppLanguage.urdu, child: Text('اردو')),
                        DropdownMenuItem(value: AppLanguage.romanUrdu, child: Text('UR')),
                      ],
                    ),
                  ),

                  // Sign Out Button
                  if (user != null) ...[
                    const Divider(height: 24),
                    _DrawerMenuItem(
                      icon: Icons.logout_rounded,
                      label: 'Sign Out',
                      iconColor: colorScheme.error,
                      textColor: colorScheme.error,
                      onTap: () => unawaited(_confirmLogout(context, ref)),
                    ),
                  ] else ...[
                    const Divider(height: 24),
                    _DrawerMenuItem(
                      icon: Icons.login_rounded,
                      label: 'Sign In',
                      iconColor: vitality.brandCyan,
                      textColor: vitality.brandCyan,
                      onTap: () => _navigateTo(context, '/auth/login'),
                    ),
                  ],
                ],
              ),
            ),

            // -----------------------------------------------------------------
            // 3. FOOTER SECTION (App Version & Branding)
            // -----------------------------------------------------------------
            Container(
              padding: const EdgeInsets.all(16),
              color: colorScheme.surfaceContainerLow,
              child: Row(
                children: [
                  AppAssets.logoWidget(isDark: isDark, height: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'HealthDastaan v1.0.0',
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Precision Health & Proactive Vitality',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.outline,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, right: 16, top: 12, bottom: 6),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.outline,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
      ),
    );
  }
}

class _DrawerMenuItem extends StatelessWidget {
  const _DrawerMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isSelected = false,
    this.iconColor,
    this.textColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isSelected;
  final Color? iconColor;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final effectiveIconColor = iconColor ?? (isSelected ? vitality.brandPrimary : colorScheme.onSurfaceVariant);
    final effectiveTextColor = textColor ?? (isSelected ? vitality.brandPrimary : colorScheme.onSurface);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: isSelected ? colorScheme.primaryContainer.withValues(alpha: 0.6) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: effectiveIconColor,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
                      color: effectiveTextColor,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: vitality.brandCyan,
                      shape: BoxShape.circle,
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
