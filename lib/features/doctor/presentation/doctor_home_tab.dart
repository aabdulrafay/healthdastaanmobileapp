import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/features/appointments/application/appointments_controller.dart';
import 'package:healthdastaan/features/appointments/data/availability_requests_api.dart';
import 'package:healthdastaan/features/appointments/data/models/appointment_model.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';

/// Redesigned Doctor Mode Home tab (G2, G4 & G5).
class DoctorHomeTab extends ConsumerStatefulWidget {
  const DoctorHomeTab({
    required this.onSelectTab,
    this.selectedIndex = 0,
    this.otherTabs = const [],
    super.key,
  });

  final int selectedIndex;
  final List<Widget> otherTabs;
  final ValueChanged<int> onSelectTab;

  @override
  ConsumerState<DoctorHomeTab> createState() => _DoctorHomeTabState();
}

class _DoctorHomeTabState extends ConsumerState<DoctorHomeTab>
    with WidgetsBindingObserver {
  AvailabilityStatusDto? _availability;
  List<ConsultationRequestDto> _incomingInstant = const [];
  bool _loadingAvail = true;
  bool _toggling = false;
  bool _dismissedGoOnlinePrompt = false;
  bool _isForeground = true;
  String? _busyReqId;
  Timer? _heartbeatTimer;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadAvailability());
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      if (!_isForeground ||
          _availability == null ||
          _availability!.status == 'offline') {
        return;
      }
      unawaited(
        ref
            .read(availabilityRequestsApiProvider)
            .sendHeartbeat()
            .then((updated) {
              if (mounted) setState(() => _availability = updated);
            })
            .catchError((_) {}),
      );
    });
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!_isForeground ||
          _availability == null ||
          _availability!.status != 'online') {
        return;
      }
      unawaited(_loadIncoming());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = state == AppLifecycleState.resumed;
    if (_isForeground) {
      unawaited(_loadAvailability());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _heartbeatTimer?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadAvailability() async {
    try {
      final api = ref.read(availabilityRequestsApiProvider);
      final avail = await api.getMyAvailability();
      if (!mounted) return;
      setState(() {
        _availability = avail;
        _loadingAvail = false;
      });
      if (avail.status == 'online') {
        await _loadIncoming();
      }
    } on Object catch (_) {
      if (mounted) setState(() => _loadingAvail = false);
    }
  }

  Future<void> _loadIncoming() async {
    try {
      final list = await ref
          .read(availabilityRequestsApiProvider)
          .listDoctorConsultationRequests();
      if (!mounted) return;
      setState(() {
        _incomingInstant = list.where((r) => r.status == 'requested').toList();
      });
    } on Object catch (_) {}
  }

  Future<void> _setOnline(bool online) async {
    setState(() => _toggling = true);
    try {
      final updated = await ref
          .read(availabilityRequestsApiProvider)
          .updateMyAvailability(online ? 'online' : 'offline');
      if (!mounted) return;
      setState(() {
        _availability = updated;
        _dismissedGoOnlinePrompt = true;
      });
      if (online) {
        await _loadIncoming();
      } else {
        setState(() => _incomingInstant = const []);
      }
    } on Object catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedError(context, err))),
        );
      }
    } finally {
      if (mounted) setState(() => _toggling = false);
    }
  }

  Future<void> _respondInstant(String id, {required bool accept}) async {
    setState(() => _busyReqId = id);
    try {
      final api = ref.read(availabilityRequestsApiProvider);
      if (accept) {
        await api.acceptConsultationRequest(id);
        await ref.read(doctorAppointmentsControllerProvider.notifier).refresh();
      } else {
        await api.declineConsultationRequest(
          id,
          reason: 'Unavailable right now',
        );
      }
      await _loadAvailability();
      await _loadIncoming();
    } on Object catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedError(context, err))),
        );
      }
    } finally {
      if (mounted) setState(() => _busyReqId = null);
    }
  }

  String? _offlineReasonText(bool isUr, String? reason) {
    switch (reason) {
      case 'heartbeat_timeout':
        return isUr
            ? 'آپ آف لائن ہیں – 10 منٹ کی غیر فعالیت کی وجہ سے۔'
            : 'You are offline – you were inactive for 10 minutes.';
      case 'busy_timeout':
        return isUr
            ? 'آپ آف لائن ہیں – پچھلی مشاورت مکمل نہ ہونے کی وجہ سے۔'
            : 'You are offline – your previous consultation timed out.';
      case 'switched_to_patient_mode':
        return isUr
            ? 'مریض موڈ میں جانے کی وجہ سے آپ آف لائن ہیں۔'
            : 'You are now offline because you switched to Patient mode.';
      case 'signed_out':
        return isUr
            ? 'سائن آؤٹ ہونے کی وجہ سے آپ آف لائن ہیں۔'
            : 'You are offline – you signed out.';
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final user = authState is Authenticated ? authState.user : null;
    final appointmentsAsync = ref.watch(doctorAppointmentsControllerProvider);
    final isUr = Localizations.localeOf(context).languageCode == 'ur';
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final status = _availability?.status ?? 'offline';
    final isOnline = status == 'online';
    final isBusy = status == 'busy';
    final offlineReasonBanner = status == 'offline'
        ? _offlineReasonText(isUr, _availability?.offlineReason)
        : null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded),
          tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
          onPressed: () =>
              HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isOnline
                    ? context.l10n.uxOnline
                    : isBusy
                    ? context.l10n.uxBusy
                    : context.l10n.uxOffline,
              ),
              const SizedBox(width: 8),
              if (_loadingAvail)
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(),
                )
              else
                Switch(
                  value: isOnline,
                  onChanged: (_toggling || isBusy) ? null : _setOnline,
                ),
            ],
          ),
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
      body: IndexedStack(
        index: widget.selectedIndex,
        children: [
          RefreshIndicator(
            onRefresh: () async {
              await Future.wait([
                _loadAvailability(),
                ref
                    .read(doctorAppointmentsControllerProvider.notifier)
                    .refresh(),
              ]);
            },
            child: ListView(
              padding: const EdgeInsets.all(DesignTokens.space16),
              children: [
                if (!_loadingAvail &&
                    status == 'offline' &&
                    !_dismissedGoOnlinePrompt &&
                    (_availability?.instantConsultationEnabled ?? true))
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: DesignTokens.space12,
                    ),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isUr
                                ? 'کیا آپ ابھی آن لائن آنا چاہتے ہیں؟'
                                : 'Do you want to go online?',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space8),
                          Wrap(
                            spacing: DesignTokens.space8,
                            children: [
                              FilledButton(
                                onPressed: _toggling
                                    ? null
                                    : () => _setOnline(true),
                                child: Text(isUr ? 'آن لائن ہوں' : 'Go online'),
                              ),
                              TextButton(
                                onPressed: () => setState(
                                  () => _dismissedGoOnlinePrompt = true,
                                ),
                                child: Text(isUr ? 'بعد میں' : 'Not now'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: isOnline
                                ? Colors.green.withValues(alpha: 0.15)
                                : isBusy
                                ? Colors.amber.withValues(alpha: 0.15)
                                : colorScheme.surfaceContainerHighest,
                            child: Icon(
                              Icons.circle,
                              size: 14,
                              color: isOnline
                                  ? Colors.green
                                  : isBusy
                                  ? Colors.amber.shade700
                                  : colorScheme.outline,
                            ),
                          ),
                          const SizedBox(width: DesignTokens.space12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isOnline
                                      ? (isUr
                                            ? 'دستیابی: آن لائن'
                                            : 'Availability: Online')
                                      : isBusy
                                      ? (isUr
                                            ? 'دستیابی: مصروف'
                                            : 'Availability: Busy')
                                      : (isUr
                                            ? 'دستیابی: آف لائن'
                                            : 'Availability: Offline'),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (offlineReasonBanner != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    offlineReasonBanner,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (_incomingInstant.isNotEmpty) ...[
                  const SizedBox(height: DesignTokens.space12),
                  for (final req in _incomingInstant)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: DesignTokens.space8,
                      ),
                      child: AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  req.counterpartName ??
                                      (isUr
                                          ? 'فوری مشاورت کی درخواست'
                                          : 'Instant request'),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    '${req.expiresAt.difference(DateTime.now()).inSeconds.clamp(0, 60)}s',
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                            if (req.reason != null &&
                                req.reason!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                req.reason!,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                            const SizedBox(height: 4),
                            Text(
                              '${req.feeCurrency} ${req.feeAmount.toStringAsFixed(0)} (${req.feeBand})',
                              style: theme.textTheme.labelMedium,
                            ),
                            const SizedBox(height: DesignTokens.space8),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton(
                                    onPressed: _busyReqId == req.id
                                        ? null
                                        : () => _respondInstant(
                                            req.id,
                                            accept: true,
                                          ),
                                    child: Text(isUr ? 'قبول کریں' : 'Accept'),
                                  ),
                                ),
                                const SizedBox(width: DesignTokens.space8),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: _busyReqId == req.id
                                        ? null
                                        : () => _respondInstant(
                                            req.id,
                                            accept: false,
                                          ),
                                    child: Text(
                                      isUr ? 'مسترد کریں' : 'Decline',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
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
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, _) => AppErrorState(
                    errorMessage: localizedError(context, err),
                    onRetry: () => ref
                        .read(doctorAppointmentsControllerProvider.notifier)
                        .refresh(),
                  ),
                  data: (items) {
                    final upcoming =
                        items
                            .where(
                              (a) =>
                                  a.status == 'booked' || a.status == 'arrived',
                            )
                            .toList()
                          ..sort((a, b) => a.startTime.compareTo(b.startTime));
                    final next = upcoming.firstOrNull;
                    final completedCount = items
                        .where((a) => a.status == 'fulfilled')
                        .length;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (next == null)
                          AppEmptyState(
                            icon: Icons.event_available_rounded,
                            title: isUr
                                ? 'آج کوئی ملاقات نہیں'
                                : 'No upcoming appointments',
                            description: isUr
                                ? 'نئے اوقات شامل کرنے کے لیے شیڈول کھولیں۔'
                                : 'Open Schedule to publish availability slots.',
                            actionLabel: isUr
                                ? 'شیڈول دیکھیں'
                                : 'Open Schedule',
                            onActionPressed: () =>
                                context.push('/doctor/schedule'),
                          )
                        else
                          _NextAppointmentCard(
                            appointment: next,
                            isUr: isUr,
                            onOpenAppointments: () => widget.onSelectTab(2),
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
                      onTap: () => widget.onSelectTab(1),
                    ),
                    _QuickActionTile(
                      icon: Icons.edit_calendar_outlined,
                      label: context.l10n.uxSchedule,
                      onTap: () => context.push('/doctor/schedule'),
                    ),
                    _QuickActionTile(
                      icon: Icons.payments_outlined,
                      label: context.l10n.uxFees,
                      onTap: () => context.push('/doctor/fees'),
                    ),
                    _QuickActionTile(
                      icon: Icons.verified_user_outlined,
                      label: context.l10n.uxConsents,
                      onTap: () => context.push('/consent/received'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ...widget.otherTabs,
        ],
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
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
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
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
