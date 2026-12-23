import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/appointments/data/availability_requests_api.dart';

const String _instantSafetyNoteEn =
    'If you are in danger or thinking about harming yourself, contact emergency services or someone you trust now.';
const String _instantSafetyNoteUr =
    'اگر آپ خطرے میں ہیں یا خود کو نقصان پہنچانے کا سوچ رہے ہیں، تو فوراً ایمرجنسی سروسز یا کسی قابل اعتماد شخص سے رابطہ کریں۔';

/// Patient-facing "Available now" online doctors section (G4).
class AvailableNowSection extends ConsumerStatefulWidget {
  const AvailableNowSection({super.key});

  @override
  ConsumerState<AvailableNowSection> createState() =>
      _AvailableNowSectionState();
}

class _AvailableNowSectionState extends ConsumerState<AvailableNowSection> {
  List<AvailableDoctorDto> _doctors = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ref
          .read(availabilityRequestsApiProvider)
          .listAvailableNow();
      if (!mounted) return;
      setState(() {
        _doctors = list;
        _loading = false;
      });
    } on Object catch (err) {
      if (mounted) {
        setState(() {
          _error = localizedError(context, err);
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUr = Localizations.localeOf(context).languageCode == 'ur';
    final theme = Theme.of(context);

    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: DesignTokens.space16, vertical: 8),
        child: LinearProgressIndicator(),
      );
    }

    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          DesignTokens.space16,
          DesignTokens.space8,
          DesignTokens.space16,
          0,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(_error!, style: theme.textTheme.bodySmall),
            ),
            TextButton(
              onPressed: _load,
              child: Text(isUr ? 'دوبارہ کوشش کریں' : 'Retry'),
            ),
          ],
        ),
      );
    }

    if (_doctors.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            DesignTokens.space16,
            DesignTokens.space8,
            DesignTokens.space16,
            DesignTokens.space4,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isUr ? 'ابھی دستیاب ڈاکٹر' : 'Available now',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh_rounded, size: 20),
                tooltip: isUr ? 'تازہ کریں' : 'Refresh',
                onPressed: _load,
              ),
            ],
          ),
        ),
        SizedBox(
          height: 178,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: DesignTokens.space16,
            ),
            itemCount: _doctors.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: DesignTokens.space12),
            itemBuilder: (ctx, index) {
              final doc = _doctors[index];
              final isNight = doc.feeBand == 'night';
              return SizedBox(
                width: 265,
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              doc.fullName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          AppStatusBadge(
                            label: isUr ? 'آن لائن' : 'Online now',
                            type: ClinicalChipType.normal,
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        doc.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      if (doc.currentFee != null)
                        Text(
                          '${doc.feeCurrency} ${doc.currentFee!.toStringAsFixed(0)}'
                          '${isNight ? (isUr ? ' • نائٹ ریٹ' : ' • Night rate') : ''}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () async {
                            await showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              useSafeArea: true,
                              builder: (_) =>
                                  InstantConsultationRequestSheet(doctor: doc),
                            );
                            if (mounted) _load();
                          },
                          child: Text(
                            isUr
                                ? 'ابھی مشاورت کی درخواست کریں'
                                : 'Request consultation now',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class InstantConsultationRequestSheet extends ConsumerStatefulWidget {
  const InstantConsultationRequestSheet({
    required this.doctor,
    super.key,
  });

  final AvailableDoctorDto doctor;

  @override
  ConsumerState<InstantConsultationRequestSheet> createState() =>
      _InstantConsultationRequestSheetState();
}

class _InstantConsultationRequestSheetState
    extends ConsumerState<InstantConsultationRequestSheet>
    with WidgetsBindingObserver {
  final _reasonController = TextEditingController();
  late String _appointmentType;
  ConsultationRequestDto? _activeRequest;
  bool _submitting = false;
  bool _isForeground = true;
  String? _error;
  Timer? _pollTimer;
  Timer? _countdownTimer;
  int _secondsLeft = 60;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appointmentType = widget.doctor.serviceMode == 'in_person'
        ? 'in_person'
        : 'online';
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _isForeground = state == AppLifecycleState.resumed;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pollTimer?.cancel();
    _countdownTimer?.cancel();
    _reasonController.dispose();
    super.dispose();
  }

  void _startWaitingPoll() {
    _pollTimer?.cancel();
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _activeRequest == null) return;
      final rem = _activeRequest!.expiresAt
          .difference(DateTime.now())
          .inSeconds
          .clamp(0, 60);
      setState(() => _secondsLeft = rem);
      if (rem == 0 && _activeRequest!.status == 'requested') {
        _pollOnce();
      }
    });
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!_isForeground || _activeRequest == null) return;
      if (_activeRequest!.status != 'requested') {
        _pollTimer?.cancel();
        _countdownTimer?.cancel();
        return;
      }
      _pollOnce();
    });
  }

  Future<void> _pollOnce() async {
    try {
      final list = await ref
          .read(availabilityRequestsApiProvider)
          .listPatientConsultationRequests();
      if (!mounted || _activeRequest == null) return;
      final match = list.where((r) => r.id == _activeRequest!.id).firstOrNull;
      if (match != null) {
        setState(() => _activeRequest = match);
        if (match.status != 'requested') {
          _pollTimer?.cancel();
          _countdownTimer?.cancel();
        }
      }
    } catch (_) {}
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final created = await ref
          .read(availabilityRequestsApiProvider)
          .createConsultationRequest(
            practitionerId: widget.doctor.practitionerId,
            appointmentType: _appointmentType,
            reason: _reasonController.text,
          );
      if (!mounted) return;
      setState(() {
        _activeRequest = created;
        _secondsLeft = created.expiresAt
            .difference(DateTime.now())
            .inSeconds
            .clamp(0, 60);
      });
      _startWaitingPoll();
    } on Object catch (err) {
      if (mounted) {
        setState(() => _error = localizedError(context, err));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _cancel() async {
    if (_activeRequest == null) return;
    try {
      await ref
          .read(availabilityRequestsApiProvider)
          .cancelConsultationRequest(_activeRequest!.id);
      _pollTimer?.cancel();
      _countdownTimer?.cancel();
      if (mounted) Navigator.of(context).pop();
    } on Object catch (err) {
      if (mounted) {
        setState(() => _error = localizedError(context, err));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUr = Localizations.localeOf(context).languageCode == 'ur';
    final theme = Theme.of(context);
    final doc = widget.doctor;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        DesignTokens.space16,
        DesignTokens.space16,
        DesignTokens.space16,
        MediaQuery.of(context).viewInsets.bottom + DesignTokens.space24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isUr
                  ? '${doc.fullName} سے فوری مشاورت'
                  : 'Instant consultation with ${doc.fullName}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: DesignTokens.space8),
            Container(
              padding: const EdgeInsets.all(DesignTokens.space12),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                isUr ? _instantSafetyNoteUr : _instantSafetyNoteEn,
                style: theme.textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: DesignTokens.space12),
            if (_error != null) ...[
              Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error),
              ),
              const SizedBox(height: DesignTokens.space8),
            ],
            if (_activeRequest == null) ...[
              if (doc.serviceMode == 'both')
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'online',
                      label: Text(isUr ? 'آن لائن' : 'Online'),
                    ),
                    ButtonSegment(
                      value: 'in_person',
                      label: Text(isUr ? 'کلینک میں' : 'In-person'),
                    ),
                  ],
                  selected: {_appointmentType},
                  onSelectionChanged: (sel) =>
                      setState(() => _appointmentType = sel.first),
                ),
              const SizedBox(height: DesignTokens.space12),
              TextField(
                controller: _reasonController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: isUr
                      ? 'مختصر وجہ (اختیاری)'
                      : 'Short reason (optional)',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: DesignTokens.space12),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        isUr ? 'درخواست بھیجیں' : 'Send consultation request',
                      ),
              ),
            ] else if (_activeRequest!.status == 'requested') ...[
              const SizedBox(height: DesignTokens.space8),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: DesignTokens.space12),
              Text(
                isUr
                    ? 'ڈاکٹر کی تصدیق کا انتظار ہے... ($_secondsLeft سیکنڈ)'
                    : 'Waiting for the doctor to confirm... (${_secondsLeft}s)',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: DesignTokens.space12),
              OutlinedButton(
                onPressed: _cancel,
                child: Text(isUr ? 'درخواست منسوخ کریں' : 'Cancel request'),
              ),
            ] else if (_activeRequest!.status == 'accepted') ...[
              Icon(
                Icons.check_circle_rounded,
                size: 44,
                color: DesignTokens.paletteOf(context)['success'],
              ),
              const SizedBox(height: DesignTokens.space8),
              Text(
                isUr
                    ? 'ڈاکٹر نے آپ کی درخواست قبول کر لی ہے!'
                    : 'Consultation confirmed!',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: DesignTokens.space12),
              FilledButton.icon(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.push(
                    Uri(
                      path: '/consent/grant',
                      queryParameters: {
                        'granteeType': 'practitioner',
                        'granteeId': doc.practitionerId,
                        'granteeName': doc.fullName,
                      },
                    ).toString(),
                  );
                },
                icon: const Icon(Icons.shield_outlined),
                label: Text(
                  isUr
                      ? 'اس ڈاکٹر کے ساتھ ریکارڈ شیئر کریں'
                      : 'Share your record with this doctor',
                ),
              ),
              const SizedBox(height: DesignTokens.space8),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.push('/appointments');
                },
                child: Text(isUr ? 'ملاقاتیں دیکھیں' : 'View appointments'),
              ),
            ] else ...[
              Text(
                _activeRequest!.status == 'expired'
                    ? (isUr
                          ? 'ڈاکٹر نے 60 سیکنڈ میں جواب نہیں دیا۔ آپ کسی اور ڈاکٹر کا انتخاب کر سکتے ہیں۔'
                          : 'No response within 60 seconds. You can choose another doctor.')
                    : (_activeRequest!.declineReason ??
                          (isUr
                              ? 'ڈاکٹر نے درخواست مسترد کر دی۔'
                              : 'The doctor declined this request.')),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: DesignTokens.space12),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(isUr ? 'بند کریں' : 'Close'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class RequestAppointmentTimeSheet extends ConsumerStatefulWidget {
  const RequestAppointmentTimeSheet({
    required this.practitionerId,
    required this.doctorName,
    super.key,
  });

  final String practitionerId;
  final String doctorName;

  @override
  ConsumerState<RequestAppointmentTimeSheet> createState() =>
      _RequestAppointmentTimeSheetState();
}

class _RequestAppointmentTimeSheetState
    extends ConsumerState<RequestAppointmentTimeSheet> {
  final _reasonController = TextEditingController();
  DateTime _selected = DateTime.now().add(const Duration(hours: 3));
  String _appointmentType = 'online';
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selected,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selected),
    );
    if (time == null || !mounted) return;
    setState(() {
      _selected = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(availabilityRequestsApiProvider)
          .createAppointmentRequest(
            practitionerId: widget.practitionerId,
            requestedStartTime: _selected,
            appointmentType: _appointmentType,
            reason: _reasonController.text,
          );
      if (mounted) Navigator.of(context).pop(true);
    } on Object catch (err) {
      if (mounted) {
        setState(() => _error = localizedError(context, err));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUr = Localizations.localeOf(context).languageCode == 'ur';
    final lang = isUr ? 'ur' : 'en';
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        DesignTokens.space16,
        DesignTokens.space16,
        DesignTokens.space16,
        MediaQuery.of(context).viewInsets.bottom + DesignTokens.space24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isUr
                ? '${widget.doctorName} سے وقت کی درخواست'
                : 'Request an appointment with ${widget.doctorName}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: DesignTokens.space8),
          Text(
            isUr
                ? 'کم از کم 2 گھنٹے بعد کا وقت منتخب کریں۔ ڈاکٹر کی تصدیق کے بعد ملاقات بک ہوگی۔'
                : 'Choose a time at least 2 hours from now. Your appointment is booked only after the doctor confirms.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: DesignTokens.space12),
          OutlinedButton.icon(
            onPressed: _pickDateTime,
            icon: const Icon(Icons.schedule_rounded),
            label: Text(DisplayFormats.pakistanDateTime(_selected, lang)),
          ),
          const SizedBox(height: DesignTokens.space12),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'online',
                label: Text(isUr ? 'آن لائن' : 'Online'),
              ),
              ButtonSegment(
                value: 'in_person',
                label: Text(isUr ? 'کلینک میں' : 'In-person'),
              ),
            ],
            selected: {_appointmentType},
            onSelectionChanged: (sel) =>
                setState(() => _appointmentType = sel.first),
          ),
          const SizedBox(height: DesignTokens.space12),
          TextField(
            controller: _reasonController,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: isUr ? 'وجہ (اختیاری)' : 'Reason (optional)',
              border: const OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: DesignTokens.space8),
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: DesignTokens.space12),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(
                    isUr
                        ? 'وقت کی درخواست بھیجیں'
                        : 'Send appointment request',
                  ),
          ),
        ],
      ),
    );
  }
}
