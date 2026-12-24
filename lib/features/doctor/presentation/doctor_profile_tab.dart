import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';

/// Redesigned Doctor Mode Profile & Settings tab (G2 & G5).
class DoctorProfileTab extends ConsumerWidget {
  const DoctorProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final authState = ref.watch(authControllerProvider);
    final user = authState is Authenticated ? authState.user : null;
    final isUr = Localizations.localeOf(context).languageCode == 'ur';
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
          onPressed: () =>
              HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(isUr ? 'پروفائل اور ترتیبات' : 'Doctor Profile & Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(DesignTokens.space16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullName ?? (isUr ? 'معالج' : 'Practitioner'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? user?.phoneNumber ?? '',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Chip(
                  label: Text(isUr ? 'ڈاکٹر موڈ' : 'Doctor mode'),
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignTokens.space12),

          if (user?.isDualRole ?? false)
            AppCard(
              child: ListTile(
                leading: const Icon(Icons.swap_horiz_rounded),
                title: Text(
                  isUr ? 'مریض موڈ میں جائیں' : 'Switch to Patient mode',
                ),
                subtitle: Text(
                  isUr
                      ? 'اپنا ہیلتھ ریکارڈ، وائٹلز اور رضامندی دیکھیں'
                      : 'Access your personal health records, vitals, and consents',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  try {
                    await ref
                        .read(authControllerProvider.notifier)
                        .switchRole('patient');
                  } on Object catch (err) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(localizedError(context, err))),
                      );
                    }
                  }
                },
              ),
            ),

          const SizedBox(height: DesignTokens.space12),
          AppCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_calendar_outlined),
                  title: Text(l10n.uxSchedule),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/doctor/schedule'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.payments_outlined),
                  title: Text(l10n.doctorFeesTitle),
                  subtitle: Text(l10n.doctorFeesSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/doctor/fees'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.people_outline_rounded),
                  title: Text(l10n.mobileSharedPatients),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/shared/patients'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: Text(l10n.uxConsents),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/consent/received'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.edit_note_rounded),
                  title: Text(
                    isUr ? 'تبدیلی کی درخواستیں' : 'Profile Change Requests',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/profile/change-requests'),
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignTokens.space12),
          AppCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(
                    isUr ? 'زبان: اردو / English' : 'Language: English / اردو',
                  ),
                  onTap: () {
                    final next = isUr ? 'en' : 'ur';
                    ref.read(localeProvider.notifier).locale = Locale(next);
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    themeMode == ThemeMode.dark
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                  ),
                  title: Text(isUr ? 'تھیم تبدیل کریں' : 'Toggle Theme'),
                  onTap: () =>
                      ref.read(themeModeProvider.notifier).toggleTheme(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(
                    Icons.logout_rounded,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  title: Text(
                    l10n.drawerSignOut,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  onTap: () =>
                      ref.read(authControllerProvider.notifier).logout(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
