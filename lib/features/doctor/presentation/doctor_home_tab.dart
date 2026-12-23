import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/features/appointments/application/appointments_controller.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';

/// Redesigned Doctor Mode Home tab (G2 & G5).
class DoctorHomeTab extends ConsumerWidget {
  const DoctorHomeTab({
    required this.onSelectTab,
    super.key,
  });

  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState is Authenticated ? authState.user : null;
    final appointmentsAsync = ref.watch(doctorAppointmentsControllerProvider);
    final isUr = Localizations.localeOf(context).languageCode == 'ur';
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
          onPressed: () => HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                user?.fullName ?? (isUr ? 'ڈاکٹر پورٹل' : 'Doctor Portal'),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Chip(
              label: Text(
                isUr ? 'ڈاکٹر موڈ' : 'Doctor mode',
                style: theme.textTheme.labelSmall,
              ),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        actions: [
          if (user?.isDualRole ?? false)
            TextButton.icon(
              onPressed: () async {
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
              icon: const Icon(Icons.swap_horiz_rounded, size: 18),
              label: Text(isUr ? 'مریض موڈ' : 'Patient'),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(doctorAppointmentsControllerProvider.notifier).refresh(),
        child: ListView(
          padding: const EdgeInsets.all(DesignTokens.space16),
          children: [
            // Availability card (wired to live G4 toggle in Part C)
            AppCard(
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.circle,
                      size: 14,
                      color: colorScheme.outline,
                    ),
                  ),
                  const SizedBox(width: DesignTokens.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isUr ? 'دستیابی: آف لائن' : 'Availability: Offline',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isUr
                              ? 'فوری مشاورت کی دستیابی اگلے مرحلے میں فعال ہوگی۔'
                              : 'Instant consultation availability activates in the next step.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: DesignTokens.space16),

            // Today's appointments highlight
            Text(
              isUr ? 'آج کی ملاقاتیں' : "Today's Appointments",
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: DesignTokens.space8),
            appointmentsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () => ref
                    .read(doctorAppointmentsControllerProvider.notifier)
                    .refresh(),
              ),
              data: (items) {
                final upcoming = items
                    .where((a) => a.status == 'booked' || a.status == 'arrived')
                    .toList()
                  ..sort((a, b) => a.startTime.compareTo(b.startTime));
                final next = upcoming.firstOrNull;
                final completedCount =
                    items.where((a) => a.status == 'fulfilled').length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (next == null)
                      AppEmptyState(
                        icon: Icons.event_available_rounded,
                        title: isUr ? 'آج کوئی ملاقات نہیں' : 'No upcoming appointments',
                        description: isUr
                            ? 'نئے اوقات شامل کرنے کے لیے شیڈول کھولیں۔'
                            : 'Open Schedule to publish availability slots.',
                        actionLabel: isUr ? 'شیڈول دیکھیں' : 'Open Schedule',
                        onActionPressed: () => onSelectTab(3),
                      )
                    else
                      _NextAppointmentCard(
                        appointment: next,
                        isUr: isUr,
                        onOpenAppointments: () => onSelectTab(2),
                      ),
                    const SizedBox(height: DesignTokens.space16),
                    Row(
                      children: [
                        Expanded(
                          child: _StatTile(
                            label: isUr ? 'طے شدہ' : 'Upcoming',
                            value: '${upcoming.length}',
                            icon: Icons.calendar_today_rounded,
                          ),
                        ),
                        const SizedBox(width: DesignTokens.space12),
                        Expanded(
                          child: _StatTile(
                            label: isUr ? 'مکمل' : 'Completed',
                            value: '$completedCount',
                            icon: Icons.check_circle_outline_rounded,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: DesignTokens.space20),

            // Quick Actions
            Text(
              isUr ? 'فوری رسائی' : 'Quick Actions',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: DesignTokens.space8),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: DesignTokens.space12,
              crossAxisSpacing: DesignTokens.space12,
              childAspectRatio: 1.9,
              children: [
                _QuickActionTile(
                  icon: Icons.inbox_rounded,
                  label: isUr ? 'درخواستیں' : 'Requests',
                  onTap: () => onSelectTab(1),
                ),
                _QuickActionTile(
                  icon: Icons.people_outline_rounded,
                  label: context.l10n.mobileSharedPatients,
                  onTap: () => context.push('/shared/patients'),
                ),
                _QuickActionTile(
                  icon: Icons.payments_outlined,
                  label: context.l10n.doctorFeesTitle,
                  onTap: () => context.push('/doctor/fees'),
                ),
                _QuickActionTile(
                  icon: Icons.verified_user_outlined,
                  label: context.l10n.drawerReceivedConsent,
                  onTap: () => context.push('/consent/received'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NextAppointmentCard extends StatelessWidget {
  const _NextAppointmentCard({
    required this.appointment,
    required this.isUr,
    required this.onOpenAppointments,
  });

  final AppointmentModel appointment;
  final bool isUr;
  final VoidCallback onOpenAppointments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule_rounded, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  DisplayFormats.pakistanDateTime(
                    appointment.startTime,
                    isUr ? 'ur' : 'en',
                  ),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Chip(
                label: Text(
                  appointment.appointmentType == 'online'
                      ? (isUr ? 'آن لائن' : 'Online')
                      : (isUr ? 'کلینک' : 'In-person'),
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            appointment.patient?.displayName ?? (isUr ? 'مریض' : 'Patient'),
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OutlinedButton(
              onPressed: onOpenAppointments,
              child: Text(isUr ? 'ملاقاتیں کھولیں' : 'View Appointments'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: DesignTokens.space12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
          ),
          child: Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
