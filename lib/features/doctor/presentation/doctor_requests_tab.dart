import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/features/appointments/application/appointments_controller.dart';
import 'package:healthdastaan/features/appointments/data/availability_requests_api.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';

/// Doctor Mode Requests tab (G4 Instant Requests & G6 Slotless Time Requests).
class DoctorRequestsTab extends ConsumerStatefulWidget {
  const DoctorRequestsTab({super.key});

  @override
  ConsumerState<DoctorRequestsTab> createState() => _DoctorRequestsTabState();
}

class _DoctorRequestsTabState extends ConsumerState<DoctorRequestsTab> {
  List<ConsultationRequestDto> _instant = const [];
  List<AppointmentRequestDto> _timeRequests = const [];
  bool _loading = true;
  Object? _errorObj;
  String? _busyId;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _errorObj = null;
    });
    try {
      final api = ref.read(availabilityRequestsApiProvider);
      final results = await Future.wait([
        api.listDoctorConsultationRequests(),
        api.listDoctorAppointmentRequests(),
      ]);
      if (!mounted) return;
      setState(() {
        _instant = results[0] as List<ConsultationRequestDto>;
        _timeRequests = results[1] as List<AppointmentRequestDto>;
        _loading = false;
      });
    } on Object catch (err) {
      if (mounted) {
        setState(() {
          _errorObj = err;
          _loading = false;
        });
      }
    }
  }

  Future<void> _acceptInstant(String id) async {
    setState(() => _busyId = id);
    try {
      await ref
          .read(availabilityRequestsApiProvider)
          .acceptConsultationRequest(id);
      await ref.read(doctorAppointmentsControllerProvider.notifier).refresh();
      await _load();
    } on Object catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedError(context, err))),
        );
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _declineInstant(String id) async {
    setState(() => _busyId = id);
    try {
      await ref
          .read(availabilityRequestsApiProvider)
          .declineConsultationRequest(id, reason: 'Unavailable right now');
      await _load();
    } on Object catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedError(context, err))),
        );
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _confirmTime(String id) async {
    setState(() => _busyId = id);
    try {
      await ref
          .read(availabilityRequestsApiProvider)
          .confirmAppointmentRequest(id);
      await ref.read(doctorAppointmentsControllerProvider.notifier).refresh();
      await _load();
    } on Object catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedError(context, err))),
        );
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _proposeTime(AppointmentRequestDto req) async {
    final now = DateTime.now();
    final initial = req.requestedStartTime.isAfter(
          now.add(const Duration(hours: 2)),
        )
        ? req.requestedStartTime.toLocal()
        : now.add(const Duration(hours: 3));
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null || !mounted) return;
    final proposed = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    setState(() => _busyId = req.id);
    try {
      await ref
          .read(availabilityRequestsApiProvider)
          .proposeAppointmentTime(
            req.id,
            proposed,
            reason: 'Alternative time proposed',
          );
      await _load();
    } on Object catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedError(context, err))),
        );
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _declineTime(String id) async {
    setState(() => _busyId = id);
    try {
      await ref
          .read(availabilityRequestsApiProvider)
          .declineAppointmentRequest(
            id,
            reason: 'Requested time not available',
          );
      await _load();
    } on Object catch (err) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedError(context, err))),
        );
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUr = Localizations.localeOf(context).languageCode == 'ur';
    final lang = isUr ? 'ur' : 'en';

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.menu_rounded),
            tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
            onPressed: () =>
                HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
          ),
          title: Text(isUr ? 'درخواستیں' : 'Requests'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _load,
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(text: isUr ? 'فوری مشاورت' : 'Instant'),
              Tab(text: isUr ? 'وقت کی درخواستیں' : 'Time Requests'),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : _errorObj != null
            ? AppErrorState(
                errorMessage: localizedError(context, _errorObj!),
                onRetry: _load,
              )
            : TabBarView(
                children: [
                  RefreshIndicator(
                    onRefresh: _load,
                    child: _instant.isEmpty
                        ? ListView(
                            padding: const EdgeInsets.all(DesignTokens.space16),
                            children: [
                              AppEmptyState(
                                icon: Icons.bolt_rounded,
                                title: isUr
                                    ? 'کوئی فوری درخواست نہیں'
                                    : 'No instant requests',
                                description: isUr
                                    ? 'جب مریض فوری مشاورت کی درخواست کریں گے تو وہ یہاں نظر آئیں گی۔'
                                    : 'Incoming instant consultation requests will appear here.',
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(DesignTokens.space16),
                            itemCount: _instant.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: DesignTokens.space12),
                            itemBuilder: (_, index) {
                              final req = _instant[index];
                              final pending = req.status == 'requested';
                              return AppCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          req.counterpartName ?? 'Patient',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        Chip(
                                          label: Text(req.status.toUpperCase()),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ],
                                    ),
                                    if (req.reason != null &&
                                        req.reason!.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(req.reason!),
                                    ],
                                    const SizedBox(height: 4),
                                    Text(
                                      '${req.feeCurrency} ${req.feeAmount.toStringAsFixed(0)} (${req.feeBand})',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                    if (pending) ...[
                                      const SizedBox(height: DesignTokens.space8),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: FilledButton(
                                              onPressed: _busyId == req.id
                                                  ? null
                                                  : () => _acceptInstant(req.id),
                                              child: Text(
                                                isUr ? 'قبول کریں' : 'Accept',
                                              ),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: DesignTokens.space8,
                                          ),
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: _busyId == req.id
                                                  ? null
                                                  : () => _declineInstant(req.id),
                                              child: Text(
                                                isUr ? 'مسترد کریں' : 'Decline',
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                  RefreshIndicator(
                    onRefresh: _load,
                    child: _timeRequests.isEmpty
                        ? ListView(
                            padding: const EdgeInsets.all(DesignTokens.space16),
                            children: [
                              AppEmptyState(
                                icon: Icons.schedule_send_rounded,
                                title: isUr
                                    ? 'کوئی وقت کی درخواست نہیں'
                                    : 'No time requests',
                                description: isUr
                                    ? 'مریضوں کی جانب سے تجویز کردہ اوقات کی درخواستیں یہاں نظر آئیں گی۔'
                                    : 'Patient appointment time requests will appear here for confirmation.',
                              ),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(DesignTokens.space16),
                            itemCount: _timeRequests.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: DesignTokens.space12),
                            itemBuilder: (_, index) {
                              final req = _timeRequests[index];
                              final pending = req.status == 'pending_doctor';
                              return AppCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          req.counterpartName ?? 'Patient',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        Chip(
                                          label: Text(req.status.toUpperCase()),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      DisplayFormats.pakistanDateTime(
                                        req.requestedStartTime,
                                        lang,
                                      ),
                                    ),
                                    Text(
                                      '${req.feeCurrency} ${req.feeAmount.toStringAsFixed(0)} (${req.feeBand})',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                    if (req.reason != null &&
                                        req.reason!.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(req.reason!),
                                    ],
                                    if (pending) ...[
                                      const SizedBox(height: DesignTokens.space8),
                                      Wrap(
                                        spacing: DesignTokens.space8,
                                        runSpacing: DesignTokens.space8,
                                        children: [
                                          FilledButton(
                                            onPressed: _busyId == req.id
                                                ? null
                                                : () => _confirmTime(req.id),
                                            child: Text(
                                              isUr ? 'تصدیق کریں' : 'Confirm',
                                            ),
                                          ),
                                          OutlinedButton(
                                            onPressed: _busyId == req.id
                                                ? null
                                                : () => _proposeTime(req),
                                            child: Text(
                                              isUr
                                                  ? 'نیا وقت تجویز کریں'
                                                  : 'Propose time',
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: _busyId == req.id
                                                ? null
                                                : () => _declineTime(req.id),
                                            child: Text(
                                              isUr ? 'مسترد کریں' : 'Decline',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}
