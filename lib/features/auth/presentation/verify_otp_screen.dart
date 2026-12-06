import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/utils/display_formats.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/data/auth_remote_data_source.dart';

class VerifyOtpScreen extends ConsumerStatefulWidget {
  const VerifyOtpScreen({super.key, this.userId, this.identifier});
  final String? userId;
  final String? identifier;

  @override
  ConsumerState<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends ConsumerState<VerifyOtpScreen> {
  final _code = TextEditingController();
  Timer? _timer;
  int _remaining = 0;
  bool _verifying = false;
  bool _resending = false;
  String? _error;

  String? get _maskedIdentifier {
    final identifier = widget.identifier;
    if (identifier == null) return null;
    final cnic = RegExp(
      r'^([0-9]{5})-?[0-9]{7}-?([0-9])$',
    ).firstMatch(identifier);
    return cnic == null ? identifier : DisplayFormats.cnic(identifier);
  }

  String get _challenge => widget.userId ?? widget.identifier ?? '';

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    final timing = ref.read(otpTimingProvider);
    _remaining = timing.remainingSeconds;
    if (_remaining == 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _remaining = timing.remainingSeconds);
      if (_remaining == 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_verifying || _resending) return;
    if (!AuthValidator.isValidOtp(_code.text)) {
      setState(() => _error = context.l10n.otpIncomplete);
      return;
    }
    if (_challenge.isEmpty) {
      setState(() => _error = context.l10n.errorOtpInvalid);
      return;
    }
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .verifyOtp(
            userId: _challenge,
            code: _code.text,
          );
      final hasApplication = await ref
          .read(authControllerProvider.notifier)
          .hasApplicationSession();
      if (mounted) {
        context.go(hasApplication ? '/auth/awaiting-approval' : '/auth/login');
      }
    } on Object catch (error) {
      if (mounted) setState(() => _error = localizedError(context, error));
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _resend() async {
    if (_resending || _verifying || _remaining > 0) return;
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .resendOtp(
            userId: _challenge,
            identifier: widget.identifier,
          );
      if (mounted) _code.clear();
    } on Object catch (error) {
      if (mounted) setState(() => _error = localizedError(context, error));
    } finally {
      if (mounted) {
        setState(() => _resending = false);
        _startTimer();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gap = SizedBox(height: DesignTokens.spacing['4']);
    final busy = _verifying || _resending;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.otpPageTitle)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(DesignTokens.spacing['6']!),
          children: [
            AppPageHeader(l10n.otpPageHeading, subtitle: _maskedIdentifier),
            gap,
            AppOtpInput(
              controller: _code,
              enabled: !busy,
              onSubmitted: (_) => unawaited(_verify()),
            ),
            if (_error case final message?) ...[
              gap,
              Semantics(liveRegion: true, child: Text(message)),
            ],
            gap,
            AppPrimaryButton(
              label: l10n.otpVerify,
              onPressed: busy ? null : _verify,
              isLoading: _verifying,
            ),
            if (_remaining > 0)
              Center(child: Text(l10n.otpResendCountdown(_remaining)))
            else
              TextButton(
                onPressed: busy ? null : _resend,
                child: Text(l10n.otpResend),
              ),
            TextButton(
              onPressed: busy ? null : () => context.go('/auth/login'),
              child: Text(l10n.otpBack),
            ),
          ],
        ),
      ),
    );
  }
}
