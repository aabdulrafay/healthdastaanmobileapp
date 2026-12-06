import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/constants/app_assets.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';
import 'package:healthdastaan/features/phr/application/observations_controller.dart';
import 'package:healthdastaan/features/phr/application/patient_profile_controller.dart';

/// Human-Centered HCI Patient Home Dashboard.
/// Streamlined visual hierarchy, 4 prioritized quick actions, concise health overview,
/// and recent clinical telemetry summary.
class HomeTabScreen extends ConsumerWidget {
  const HomeTabScreen({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final authState = ref.watch(authControllerProvider);
    final profileAsync = ref.watch(patientProfileControllerProvider);
    final observationsAsync = ref.watch(observationsControllerProvider);

    final patientName = authState is Authenticated
        ? authState.user.givenName ?? authState.user.fullName
        : 'Patient';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Open Menu',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () =>
              HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Row(
          children: [
            AppAssets.logoWidget(isDark: isDark, height: 26),
            const SizedBox(width: 8),
            Text(
              l10n.appTitle,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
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
          IconButton(
            tooltip: 'Patient Profile',
            icon: const Icon(Icons.person_pin_rounded),
            onPressed: () => context.push('/profile'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            ref.read(patientProfileControllerProvider.notifier).refresh(),
            ref.read(observationsControllerProvider.notifier).refresh(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            // A. HEADER: Personalized Greeting Banner
            AppCard(
              telemetryState: ClinicalTelemetryState.cleared,
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  ClinicalAvatarImage(
                    initials: authState is Authenticated
                        ? authState.user.initials
                        : 'P',
                    size: 52,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_getGreeting()}, $patientName',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Your health summary & daily wellness portal',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Practitioner Care Portal Banner
            if (authState is Authenticated &&
                authState.user.isPractitioner) ...[
              AppCard(
                telemetryState: ClinicalTelemetryState.monitoring,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.shield_outlined,
                        color: vitality.brandCyan,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Received Patient Consents',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Inspect records authorized by patients for care coordination',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.push('/consent/received'),
                      child: const Text('View All'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // B. HEALTH OVERVIEW: Concise Patient Profile & Latest Vitals Summary
            const AppSectionHeader(
              title: 'Health Overview',
              subtitle: 'Active record status & latest telemetry',
            ),
            profileAsync.when(
              loading: () => const ClinicalCardShimmer(),
              error: (err, _) => AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () => ref
                    .read(patientProfileControllerProvider.notifier)
                    .refresh(),
              ),
              data: (profile) => AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Blood Type',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          profile.bloodType ?? 'O+',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: vitality.brandPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24, child: VerticalDivider()),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Active Identifiers',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${profile.identifiers.length} Registered',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24, child: VerticalDivider()),
                    const AppStatusBadge(
                      label: 'Verified Active',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // C. QUICK ACTIONS: Exactly 4 Prioritized Action Cards
            const AppSectionHeader(
              title: 'Quick Actions',
              subtitle: 'Key healthcare services & record access',
            ),
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _QuickActionCard(
                  icon: Icons.calendar_month_rounded,
                  iconColor: vitality.brandPrimary,
                  title: 'Book Appointment',
                  subtitle: 'Find doctor',
                  onTap: () => context.push('/doctors'),
                ),
                _QuickActionCard(
                  icon: Icons.psychology_rounded,
                  iconColor: vitality.brandCyan,
                  title: 'Mental Health',
                  subtitle: 'Wellness portal',
                  onTap: () => context.push('/mental-health'),
                ),
                _QuickActionCard(
                  icon: Icons.folder_shared_rounded,
                  iconColor: vitality.brandEmerald,
                  title: 'Health Records',
                  subtitle: 'Book of Life',
                  onTap: () => context.push('/book-of-life'),
                ),
                _QuickActionCard(
                  icon: Icons.shield_rounded,
                  iconColor: vitality.brandAccent,
                  title: 'My Consent',
                  subtitle: 'Privacy & Sharing',
                  onTap: () => context.push('/consent'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // D. RECENT ACTIVITY: Max 2 Recent Vitals / Observations
            AppSectionHeader(
              title: 'Recent Activity',
              subtitle: 'Latest physiological readings',
              actionLabel: 'View All',
              onActionPressed: () => context.push('/phr/observations'),
            ),
            observationsAsync.when(
              loading: () => const ClinicalListShimmer(itemCount: 2),
              error: (err, _) => AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () =>
                    ref.read(observationsControllerProvider.notifier).refresh(),
              ),
              data: (paginated) {
                if (paginated.items.isEmpty) {
                  return AppEmptyState(
                    title: 'No Vitals Recorded Yet',
                    description:
                        'Log your heart rate, blood pressure, or SpO2 telemetry.',
                    icon: Icons.favorite_border_rounded,
                    actionLabel: 'Log Vital Reading',
                    onActionPressed: () =>
                        context.push('/phr/observations/add'),
                  );
                }

                final recentItems = paginated.items.take(2).toList();
                return Column(
                  children: recentItems.map((obs) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ClinicalVitalsTracker(
                        label: obs.codeDisplay,
                        value: obs.formattedValue,
                        unit: obs.formattedUnit,
                        progress: (obs.valueNumeric != null
                            ? (obs.valueNumeric! / 150).clamp(0.1, 1.0)
                            : 0.75),
                        icon: obs.category == 'vital_signs'
                            ? Icons.favorite_rounded
                            : Icons.science_rounded,
                        statusText: obs.isActive
                            ? 'Active Telemetry'
                            : 'Archived',
                      ),
                    );
                  }).toList(),
                );
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.outline,
              fontSize: 11,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
