import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/router/auth_guard.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/network/dio_client.dart';
import 'package:healthdastaan/core/network/error_mapper.dart';
import 'package:healthdastaan/core/network/refinement_api.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/utils/refinement_validation.dart';
import 'package:healthdastaan/core/widgets/step_progress.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  ConsumerState<CompleteProfileScreen> createState() =>
      _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  int? _review;
  final _tracked = <String>{};
  final _formKey = GlobalKey<FormState>();

  // Patient demographic fields
  final _fullNameCtrl = TextEditingController();
  final _nationalityCtrl = TextEditingController();
  final _nationalIdCtrl = TextEditingController();
  DateTime? _dob;
  String _gender = 'male';

  // Practitioner fields
  final _categoryCtrl = TextEditingController();
  final _regAuthorityCtrl = TextEditingController(text: 'PMDC');
  final _regNumberCtrl = TextEditingController();
  final _qualificationCtrl = TextEditingController();
  final _specializationCtrl = TextEditingController();
  final _practiceAddressCtrl = TextEditingController();
  final _feeCtrl = TextEditingController();
  final _nightFeeCtrl = TextEditingController();

  // Contact verification fields
  final _phoneValueCtrl = TextEditingController();
  final _phoneOtpCtrl = TextEditingController();
  final _emailValueCtrl = TextEditingController();
  final _emailOtpCtrl = TextEditingController();
  bool _phoneCodeSent = false;
  bool _emailCodeSent = false;

  bool _initializedFromUser = false;
  bool _saving = false;
  Object? _error;
  String? _statusMessage;
  bool _lockedDemographicHint = false;

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _nationalityCtrl.dispose();
    _nationalIdCtrl.dispose();
    _categoryCtrl.dispose();
    _regAuthorityCtrl.dispose();
    _regNumberCtrl.dispose();
    _qualificationCtrl.dispose();
    _specializationCtrl.dispose();
    _practiceAddressCtrl.dispose();
    _feeCtrl.dispose();
    _nightFeeCtrl.dispose();
    _phoneValueCtrl.dispose();
    _phoneOtpCtrl.dispose();
    _emailValueCtrl.dispose();
    _emailOtpCtrl.dispose();
    super.dispose();
  }

  void _seedControllers(Authenticated auth) {
    if (_initializedFromUser) return;
    _initializedFromUser = true;
    final user = auth.user;
    if (user.fullName.isNotEmpty) {
      _fullNameCtrl.text = user.fullName;
    }
    if (user.nationalityCode != null && user.nationalityCode!.isNotEmpty) {
      _nationalityCtrl.text = user.nationalityCode!;
    }
    if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty) {
      _phoneValueCtrl.text = user.phoneNumber!;
    }
    if (user.email != null && user.email!.isNotEmpty) {
      _emailValueCtrl.text = user.email!;
    }
  }

  Future<void> _savePatientFields(Set<String> fields) async {
    if (!(_formKey.currentState?.validate() ?? true)) return;
    setState(() {
      _saving = true;
      _error = null;
      _statusMessage = null;
    });
    try {
      final api = ref.read(refinementApiProvider);
      final body = <String, dynamic>{};
      if (fields.contains('full_name') &&
          _fullNameCtrl.text.trim().isNotEmpty) {
        final parts = _fullNameCtrl.text.trim().split(RegExp(r'\s+'));
        body['givenName'] = parts.first;
        if (parts.length > 1) {
          body['familyName'] = parts.sublist(1).join(' ');
        }
      }
      if (fields.contains('date_of_birth') && _dob != null) {
        body['dob'] = _dob!.toIso8601String().split('T').first;
      }
      if (fields.contains('sex')) {
        body['gender'] = _gender;
      }
      if (fields.contains('nationality') &&
          _nationalityCtrl.text.trim().isNotEmpty) {
        body['nationalityCode'] = _nationalityCtrl.text.trim().toUpperCase();
      }

      if (body.isNotEmpty) {
        await api.request('/phr/me', method: 'PATCH', body: body);
      }
      if (fields.contains('national_id') &&
          _nationalIdCtrl.text.trim().isNotEmpty) {
        final rawId = _nationalIdCtrl.text.trim();
        final cnic = RefinementValidation.cnic(rawId);
        await api.request(
          '/phr/me/identifiers',
          method: 'POST',
          body: {
            'idType': cnic != null ? 'cnic' : 'passport',
            'value': cnic ?? rawId,
          },
        );
      }
      await ref.read(authControllerProvider.notifier).refreshProfile();
      if (!mounted) return;
      ref.read(profileActionProvider.notifier).clear();
      _handlePostRefreshNavigation();
    } on Object catch (err) {
      if (!mounted) return;
      final mapped = ErrorMapper.fromObject(err);
      setState(() {
        _error = err;
        if (mapped.errorCode == 'FIELD_LOCKED') {
          _lockedDemographicHint = true;
        }
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _savePractitionerFields(Set<String> fields) async {
    if (!(_formKey.currentState?.validate() ?? true)) return;
    setState(() {
      _saving = true;
      _error = null;
      _statusMessage = null;
    });
    try {
      final api = ref.read(refinementApiProvider);
      final body = <String, dynamic>{};
      if (fields.contains('category') && _categoryCtrl.text.trim().isNotEmpty) {
        body['categoryReferenceCode'] = _categoryCtrl.text.trim();
      }
      if (fields.contains('registration_authority') &&
          _regAuthorityCtrl.text.trim().isNotEmpty) {
        body['registrationAuthority'] = _regAuthorityCtrl.text.trim();
      }
      if (fields.contains('registration_number') &&
          _regNumberCtrl.text.trim().isNotEmpty) {
        body['registrationNumber'] = _regNumberCtrl.text.trim().toUpperCase();
      }
      if (fields.contains('qualification') &&
          _qualificationCtrl.text.trim().isNotEmpty) {
        body['qualification'] = _qualificationCtrl.text.trim();
      }
      if (fields.contains('specialization') &&
          _specializationCtrl.text.trim().isNotEmpty) {
        body['specialtyCode'] = _specializationCtrl.text.trim();
      }
      if (fields.contains('practice_address') &&
          _practiceAddressCtrl.text.trim().isNotEmpty) {
        body['practiceAddress'] = _practiceAddressCtrl.text.trim();
      }
      if (fields.contains('fee') && _feeCtrl.text.trim().isNotEmpty) {
        body['feeAmount'] = int.parse(_feeCtrl.text.trim());
        if (_nightFeeCtrl.text.trim().isNotEmpty) {
          body['feeNightAmount'] = int.parse(_nightFeeCtrl.text.trim());
        }
        body['feeCurrency'] = 'PKR';
      }

      if (body.isNotEmpty) {
        await api.request('/practitioners/me', method: 'PATCH', body: body);
      }
      await ref.read(authControllerProvider.notifier).refreshProfile();
      if (!mounted) return;
      ref.read(profileActionProvider.notifier).clear();
      _handlePostRefreshNavigation();
    } on Object catch (err) {
      if (!mounted) return;
      final mapped = ErrorMapper.fromObject(err);
      setState(() {
        _error = err;
        if (mapped.errorCode == 'FIELD_LOCKED') {
          _lockedDemographicHint = true;
        }
      });
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _handleVerifyChannel({
    required String channel,
    required bool confirm,
  }) async {
    setState(() {
      _saving = true;
      _error = null;
      _statusMessage = null;
    });
    try {
      final api = ref.read(refinementApiProvider);
      final isPhone = channel == 'phone';
      final rawVal = isPhone
          ? _phoneValueCtrl.text.trim()
          : _emailValueCtrl.text.trim().toLowerCase();
      final normalized = isPhone && rawVal.isNotEmpty
          ? AuthValidator.normalizePhone(rawVal)
          : rawVal;

      await api.request(
        confirm ? '/auth/me/verify/confirm' : '/auth/me/verify/start',
        method: 'POST',
        body: {
          'channel': channel,
          if (confirm)
            'code': (isPhone ? _phoneOtpCtrl : _emailOtpCtrl).text.trim(),
          if (!confirm && normalized != null && normalized.isNotEmpty)
            'newValue': normalized,
        },
      );
      if (!mounted) return;
      if (confirm) {
        (isPhone ? _phoneOtpCtrl : _emailOtpCtrl).clear();
        await ref.read(authControllerProvider.notifier).refreshProfile();
        if (!mounted) return;
        setState(() {
          if (isPhone) {
            _phoneCodeSent = false;
          } else {
            _emailCodeSent = false;
          }
          _statusMessage = context.l10n.c1Verified;
        });
        _handlePostRefreshNavigation();
      } else {
        setState(() {
          if (isPhone) {
            _phoneCodeSent = true;
          } else {
            _emailCodeSent = true;
          }
        });
      }
    } on Object catch (err) {
      if (mounted) setState(() => _error = err);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _handlePostRefreshNavigation() {
    final auth = ref.read(authControllerProvider);
    if (auth is Authenticated && auth.user.profileStatus == 'complete') {
      ref.read(authRouterNotifierProvider).continueLater();
      context.go('/home');
    } else {
      setState(() => _statusMessage = context.l10n.mobileSave);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final requiredFields = ref.watch(profileActionProvider);
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    if (auth is! Authenticated) return const SizedBox.shrink();

    _seedControllers(auth);

    final fields = <String>{
      ...auth.user.missingFields,
      ...?requiredFields,
    };
    _tracked.addAll(fields);

    // Stage 2 for doctors/orgs whose profile is complete and awaiting admin approval
    if (fields.isEmpty && auth.user.profileStatus == 'pending_review') {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.c1PendingReview)),
        body: Padding(
          padding: const EdgeInsets.all(DesignTokens.space20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(DesignTokens.space16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.hourglass_top_rounded,
                        size: 36,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: DesignTokens.space12),
                      Text(
                        l10n.c1PendingReview,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: DesignTokens.space8),
                      Text(
                        l10n.c1PendingReview,
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.space16),
              FilledButton(
                onPressed: () =>
                    ref.read(authControllerProvider.notifier).refreshProfile(),
                child: Text(l10n.retry),
              ),
              const SizedBox(height: DesignTokens.space8),
              OutlinedButton(
                onPressed: () {
                  ref.read(authRouterNotifierProvider).continueLater();
                  context.go('/home');
                },
                child: Text(l10n.c1ContinueLater),
              ),
            ],
          ),
        ),
      );
    }

    if (fields.isEmpty && auth.user.profileStatus == 'complete') {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.c1CompleteProfile)),
        body: Padding(
          padding: const EdgeInsets.all(DesignTokens.space20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(DesignTokens.space16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: DesignTokens.paletteOf(context)['success'],
                      ),
                      const SizedBox(width: DesignTokens.space12),
                      Expanded(child: Text(l10n.c1Verified)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: DesignTokens.space16),
              FilledButton(
                onPressed: () {
                  ref.read(authRouterNotifierProvider).continueLater();
                  context.go('/home');
                },
                child: Text(l10n.c1ContinueLater),
              ),
            ],
          ),
        ),
      );
    }

    final hasPatientFields = _tracked.any(
      const {
        'full_name',
        'date_of_birth',
        'sex',
        'nationality',
        'national_id',
      }.contains,
    );
    final hasPractitionerFields = _tracked.any(
      const {
        'category',
        'registration_authority',
        'registration_number',
        'qualification',
        'specialization',
        'practice_address',
        'fee',
      }.contains,
    );

    final steps = <String, List<String>>{
      if (hasPatientFields)
        l10n.uxDetails: [
          'full_name',
          'date_of_birth',
          'sex',
          'nationality',
          'national_id',
        ],
      if (_tracked.contains('verified_phone') ||
          _tracked.contains('verified_email'))
        l10n.uxVerify: ['verified_phone', 'verified_email'],
      if (hasPractitionerFields)
        l10n.uxPractice: [
          'category',
          'registration_authority',
          'registration_number',
          'qualification',
          'specialization',
          'practice_address',
          'fee',
        ],
      if (_tracked.contains('credential_documents') &&
          !auth.user.isPractitioner)
        l10n.uxCredentials: ['credential_documents'],
    };
    final current = steps.keys.toList().indexWhere(
      (title) => steps[title]!.any(fields.contains),
    );
    final index = (_review != null && _review! < current) ? _review! : current;
    final active = index < 0 || index != current
        ? null
        : steps.keys.elementAt(current);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.c1CompleteProfile)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(DesignTokens.space16),
          children: [
            if (index >= 0) StepProgress(index, steps.keys.toList()),
            if (index >= 0 && index < current) ...[
              const Icon(Icons.check_circle_outline_rounded),
              FilledButton(
                onPressed: () => setState(
                  () => _review = index + 1 == current ? null : index + 1,
                ),
                child: Text(l10n.uxNext),
              ),
            ],
            if (_statusMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                child: Text(
                  _statusMessage!,
                  style: TextStyle(
                    color: DesignTokens.paletteOf(context)['success'],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    localizedError(context, _error!),
                    style: TextStyle(
                      color: colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            if (_lockedDemographicHint)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: Text(l10n.c1Locked),
                  trailing: TextButton(
                    onPressed: () => context.push('/profile/change-requests'),
                    child: Text(l10n.c1RequestChange),
                  ),
                ),
              ),
            if (active == l10n.uxDetails) ...[
              if (fields.contains('full_name'))
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                  child: TextFormField(
                    controller: _fullNameCtrl,
                    decoration: InputDecoration(labelText: l10n.mobileFullName),
                    validator: (v) => RefinementValidation.name(v)
                        ? null
                        : localizedErrorCode(context, 'VALIDATION_FAILED'),
                  ),
                ),
              if (fields.contains('date_of_birth'))
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _dob ?? DateTime(1995),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null && mounted) {
                        setState(() => _dob = picked);
                      }
                    },
                    icon: const Icon(Icons.cake_rounded),
                    label: Text(
                      _dob == null
                          ? l10n.mobileDateOfBirthRequired
                          : _dob!.toIso8601String().split('T').first,
                    ),
                  ),
                ),
              if (fields.contains('sex'))
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                  child: DropdownButtonFormField<String>(
                    initialValue: _gender,
                    decoration: InputDecoration(labelText: l10n.mobileGender),
                    items: [
                      DropdownMenuItem(
                        value: 'male',
                        child: Text(l10n.mobileMale),
                      ),
                      DropdownMenuItem(
                        value: 'female',
                        child: Text(l10n.mobileFemale),
                      ),
                      DropdownMenuItem(
                        value: 'other',
                        child: Text(l10n.mobileOther),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _gender = v);
                    },
                  ),
                ),
              if (fields.contains('nationality'))
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                  child: TextFormField(
                    controller: _nationalityCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.mobileNationalityRequired,
                      hintText: 'PK',
                    ),
                  ),
                ),
              if (fields.contains('national_id'))
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                  child: TextFormField(
                    controller: _nationalIdCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.mobileNationalIdCnic,
                      hintText: '12345-1234567-1',
                    ),
                  ),
                ),
              FilledButton(
                onPressed: _saving ? null : () => _savePatientFields(fields),
                child: Text(l10n.mobileSave),
              ),
              const SizedBox(height: DesignTokens.space16),
            ],
            if (active == l10n.uxPractice) ...[
              if (fields.contains('category'))
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                  child: TextFormField(
                    controller: _categoryCtrl,
                    decoration: InputDecoration(labelText: l10n.mobileCategory),
                  ),
                ),
              if (fields.contains('registration_authority'))
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                  child: TextFormField(
                    controller: _regAuthorityCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Registration authority',
                    ),
                  ),
                ),
              if (fields.contains('registration_number'))
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                  child: TextFormField(
                    controller: _regNumberCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.mobileCouncilRegistrationNumberRequired,
                    ),
                  ),
                ),
              if (fields.contains('qualification'))
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                  child: TextFormField(
                    controller: _qualificationCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.mobilePersonalProfileQualifications,
                    ),
                  ),
                ),
              if (fields.contains('specialization'))
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                  child: TextFormField(
                    controller: _specializationCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.c1Specialization,
                    ),
                  ),
                ),
              if (fields.contains('practice_address'))
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                  child: TextFormField(
                    controller: _practiceAddressCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.c1PracticeAddress,
                    ),
                  ),
                ),
              if (fields.contains('fee')) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                  child: TextFormField(
                    controller: _feeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.doctorDayFeeInput,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: DesignTokens.space12),
                  child: TextFormField(
                    controller: _nightFeeCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.doctorNightFeeInput,
                    ),
                  ),
                ),
              ],
              FilledButton(
                onPressed: _saving
                    ? null
                    : () => _savePractitionerFields(fields),
                child: Text(l10n.mobileSave),
              ),
              const SizedBox(height: DesignTokens.space16),
            ],
            if (active == l10n.uxCredentials)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.upload_file_rounded),
                  title: Text(l10n.documentsTitle),
                  trailing: FilledButton(
                    onPressed: () => context.push('/auth/awaiting-approval'),
                    child: Text(l10n.uploadDocument),
                  ),
                ),
              ),
            if (active == l10n.uxVerify && fields.contains('verified_phone'))
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(DesignTokens.space12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.c1VerifyPhone,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: DesignTokens.space8),
                      TextFormField(
                        controller: _phoneValueCtrl,
                        decoration: InputDecoration(
                          labelText: l10n.c1NewPhone,
                          hintText: '0300-1234567',
                        ),
                      ),
                      if (_phoneCodeSent) ...[
                        const SizedBox(height: DesignTokens.space8),
                        TextFormField(
                          controller: _phoneOtpCtrl,
                          decoration: InputDecoration(
                            labelText: l10n.otpLabel,
                          ),
                        ),
                      ],
                      const SizedBox(height: DesignTokens.space8),
                      FilledButton(
                        onPressed: _saving
                            ? null
                            : () => _handleVerifyChannel(
                                channel: 'phone',
                                confirm: _phoneCodeSent,
                              ),
                        child: Text(
                          _phoneCodeSent ? l10n.c1ConfirmCode : l10n.c1SendCode,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (active == l10n.uxVerify && fields.contains('verified_email'))
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(DesignTokens.space12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.c1VerifyEmail,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: DesignTokens.space8),
                      TextFormField(
                        controller: _emailValueCtrl,
                        decoration: InputDecoration(labelText: l10n.c1NewEmail),
                      ),
                      if (_emailCodeSent) ...[
                        const SizedBox(height: DesignTokens.space8),
                        TextFormField(
                          controller: _emailOtpCtrl,
                          decoration: InputDecoration(
                            labelText: l10n.otpLabel,
                          ),
                        ),
                      ],
                      const SizedBox(height: DesignTokens.space8),
                      FilledButton(
                        onPressed: _saving
                            ? null
                            : () => _handleVerifyChannel(
                                channel: 'email',
                                confirm: _emailCodeSent,
                              ),
                        child: Text(
                          _emailCodeSent ? l10n.c1ConfirmCode : l10n.c1SendCode,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: DesignTokens.space16),
            if (index > 0)
              TextButton(
                onPressed: _saving
                    ? null
                    : () => setState(() => _review = index - 1),
                child: Text(l10n.mobileBack),
              ),
            OutlinedButton(
              onPressed: () {
                ref.read(authRouterNotifierProvider).continueLater();
                context.go('/home');
              },
              child: Text(l10n.c1ContinueLater),
            ),
          ],
        ),
      ),
    );
  }
}
