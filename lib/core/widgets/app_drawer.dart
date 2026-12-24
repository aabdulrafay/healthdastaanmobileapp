import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/constants/app_assets.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/auth/presentation/profile_labels.dart';

/// HCI-focused Left Navigation Drawer for HealthDastaan.
/// Implements role-based items, active item highlighting, accessibility targets (>=48dp),
/// light/dark mode support, and error-preventative sign-out confirmation.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({this.onDoctorProfile, super.key});
  final VoidCallback? onDoctorProfile;

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radiusXLarge),
        ),
        title: Row(
          children: [
            Icon(
              Icons.logout_rounded,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: DesignTokens.space8),
            Text(context.l10n.drawerEndSession),
          ],
        ),
        content: Text(
          context.l10n.drawerSignOutConfirm,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: Text(context.l10n.drawerCancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(
              context.l10n.drawerSignOut,
            ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
              onTap: () {
                if (onDoctorProfile != null) {
                  Navigator.of(context).pop();
                  onDoctorProfile!();
                } else {
                  _navigateTo(context, '/profile');
                }
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(
                  DesignTokens.space20,
                  DesignTokens.space20,
                  DesignTokens.space20,
                  DesignTokens.space16,
                ),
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
                        ClinicalAvatarImage(
                          initials: user?.initials ?? 'G',
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user == null
                                    ? l10n.drawerGuest
                                    : profileName(context, user),
                                style: textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user == null
                                    ? l10n.drawerGuestSignIn
                                    : profileContact(context, user),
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
                    const SizedBox(height: DesignTokens.space12),
                    // Role Badge
                    Wrap(
                      spacing: 6,
                      children: [
                        if (user?.isDualRole ?? false)
                          ClinicalStatusChip(
                            label: context.l10n.drawerDualRole,
                            type: ClinicalChipType.review,
                          )
                        else if (user?.isPractitioner ?? false)
                          ClinicalStatusChip(
                            label: context.l10n.drawerPractitioner,
                            type: ClinicalChipType.normal,
                          )
                        else if (user?.isPatient ?? false)
                          ClinicalStatusChip(
                            label: context.l10n.drawerPatient,
                            type: ClinicalChipType.normal,
                          )
                        else
                          ClinicalStatusChip(
                            label: context.l10n.drawerGuest,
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
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignTokens.space12,
                  vertical: DesignTokens.space12,
                ),
                children: [
                  if (ref.watch(activeModeProvider) == 'patient')
                    _DrawerMenuItem(
                      icon: Icons.contact_emergency_outlined,
                      label: l10n.uxEmergency,
                      isSelected: currentLocation == '/phr/contacts',
                      onTap: () => _navigateTo(context, '/phr/contacts'),
                    ),
                  if (user?.isDualRole ?? false) ...[
                    const Divider(height: 24),
                    _DrawerMenuItem(
                      icon: Icons.swap_horiz_rounded,
                      label: ref.watch(activeModeProvider) == 'practitioner'
                          ? (context.l10n.uxPatient)
                          : (context.l10n.uxDoctor),
                      onTap: () async {
                        final target =
                            ref.read(activeModeProvider) == 'practitioner'
                            ? 'patient'
                            : 'practitioner';
                        Navigator.of(context).pop();
                        await ref
                            .read(authControllerProvider.notifier)
                            .switchRole(target);
                      },
                    ),
                  ],

                  const Divider(height: 24),
                  _SectionHeader(title: context.l10n.drawerPreferences),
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
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: DesignTokens.space16,
                    ),
                    leading: Icon(
                      isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      color: isDark
                          ? DesignTokens.paletteOf(context)['info']
                          : vitality.brandPrimary,
                      size: 22,
                    ),
                    title: Text(
                      isDark
                          ? context.l10n.switchToLightMode
                          : context.l10n.switchToDarkMode,
                      style: textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: Switch(
                      value: isDark,
                      activeThumbColor: vitality.brandCyan,
                      onChanged: (_) {
                        ref.read(themeModeProvider.notifier).toggleTheme();
                      },
                    ),
                  ),

                  // Sign Out Button
                  if (user != null) ...[
                    const Divider(height: 24),
                    _DrawerMenuItem(
                      icon: Icons.logout_rounded,
                      label: context.l10n.drawerSignOut,
                      iconColor: colorScheme.error,
                      textColor: colorScheme.error,
                      onTap: () => unawaited(_confirmLogout(context, ref)),
                    ),
                  ] else ...[
                    const Divider(height: 24),
                    _DrawerMenuItem(
                      icon: Icons.login_rounded,
                      label: context.l10n.drawerSignIn,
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
              padding: const EdgeInsets.all(DesignTokens.space16),
              color: colorScheme.surfaceContainerLow,
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: AppAssets.emblemWidget(isDark: isDark, size: 24),
                  ),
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
                          context.l10n.uxTagline,
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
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
      padding: const EdgeInsets.only(
        left: DesignTokens.space16,
        right: DesignTokens.space16,
        top: DesignTokens.space12,
        bottom: DesignTokens.space4,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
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

    final effectiveIconColor =
        iconColor ??
        (isSelected ? vitality.brandPrimary : colorScheme.onSurfaceVariant);
    final effectiveTextColor =
        textColor ??
        (isSelected ? vitality.brandPrimary : colorScheme.onSurface);

    return Material(
      color: isSelected
          ? colorScheme.primaryContainer.withValues(alpha: 0.6)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(DesignTokens.radiusMedium),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignTokens.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignTokens.space16,
            vertical: DesignTokens.space12,
          ),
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
    );
  }
}
