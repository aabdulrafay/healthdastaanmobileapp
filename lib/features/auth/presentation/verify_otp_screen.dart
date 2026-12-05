import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

/// 6-Digit OTP Verification Screen for Account Activation and Identity Verification.
/// Features 6 PIN digit boxes, clipboard auto-paste, and clean email/phone display.
class VerifyOtpScreen extends ConsumerStatefulWidget {
  const VerifyOtpScreen({
    super.key,
    this.userId,
    this.identifier,
  });

  final String? userId;
  final String? identifier;

  @override
  ConsumerState<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends ConsumerState<VerifyOtpScreen> {
  late final String _internalUserId;
  final List<TextEditingController> _pinControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  int _resendCountdown = 60;
  Timer? _countdownTimer;
  String? _errorMessage;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _internalUserId = widget.userId ?? widget.identifier ?? '';
    _startCountdown();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    for (final controller in _pinControllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    setState(() => _resendCountdown = 60);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() => _resendCountdown--);
      } else {
        timer.cancel();
      }
    });
  }

  String get _otpCode => _pinControllers.map((c) => c.text.trim()).join();

  String get _displayIdentifier {
    final raw = widget.identifier;
    if (raw != null && raw.isNotEmpty) {
      if (raw.contains('@') || raw.startsWith('+') || RegExp(r'^\d+$').hasMatch(raw)) {
        return raw;
      }
    }
    return 'your registered Email or Mobile';
  }

  Future<void> _pasteOtpFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.replaceAll(RegExp(r'\D'), '') ?? '';

    if (text.length >= 6) {
      for (var i = 0; i < 6; i++) {
        _pinControllers[i].text = text[i];
      }
      _focusNodes[5].unfocus();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF00875A),
            behavior: SnackBarBehavior.floating,
            content: Text('6-digit verification code pasted from clipboard.'),
          ),
        );
        await _handleVerify();
      }
    } else if (text.isNotEmpty) {
      for (var i = 0; i < text.length && i < 6; i++) {
        _pinControllers[i].text = text[i];
      }
      _focusNodes[text.length.clamp(0, 5)].requestFocus();
    }
  }

  Future<void> _handleVerify() async {
    setState(() => _errorMessage = null);
    final userId = _internalUserId.trim();
    final code = _otpCode;

    if (userId.isEmpty) {
      setState(() => _errorMessage = 'User identifier is missing.');
      return;
    }

    if (!AuthValidator.isValidOtp(code)) {
      setState(() => _errorMessage = 'Please enter all 6 digits of the verification code.');
      return;
    }

    try {
      await ref.read(authControllerProvider.notifier).verifyOtp(
            userId: userId,
            code: code,
          );

      if (mounted) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: const Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: Color(0xFF00875A)),
                  SizedBox(width: 10),
                  Text('Account Verified'),
                ],
              ),
              content: const Text(
                'Your HealthDastaan clinical account has been verified successfully. You can now log in with your credentials.',
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    context.go('/auth/login');
                  },
                  child: const Text('Proceed to Login'),
                ),
              ],
            );
          },
        );
      }
    } on AppException catch (e) {
      if (mounted) {
        final lower = e.message.toLowerCase();
        setState(() {
          _errorMessage = lower.contains('expired')
              ? 'Your verification code has expired. Please start registration again.'
              : e.message;
        });
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    }
  }

  Future<void> _handleResend() async {
    final userId = _internalUserId.trim();
    if (userId.isEmpty) {
      setState(() => _errorMessage = 'User identifier required to resend verification code.');
      return;
    }

    setState(() {
      _isResending = true;
      _errorMessage = null;
    });

    try {
      await ref.read(authControllerProvider.notifier).resendOtp(
            userId: userId,
            identifier: widget.identifier,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF00875A),
            behavior: SnackBarBehavior.floating,
            content: Text('A fresh 6-digit verification code has been sent!'),
          ),
        );
        _startCountdown();
      }
    } on AppException catch (e) {
      if (mounted) {
        final lower = e.message.toLowerCase();
        setState(() {
          _errorMessage = lower.contains('expired')
              ? 'Your verification code has expired. Please start registration again.'
              : e.message;
        });
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  void _onDigitChanged(int index, String value) {
    if (value.length > 1) {
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (var i = 0; i < 6 && i < digits.length; i++) {
        _pinControllers[i].text = digits[i];
      }
      if (digits.length >= 6) {
        _focusNodes[5].unfocus();
        unawaited(_handleVerify());
      } else {
        _focusNodes[digits.length.clamp(0, 5)].requestFocus();
      }
      return;
    }

    if (value.isNotEmpty) {
      if (index < 5) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
        if (_otpCode.length == 6) {
          unawaited(_handleVerify());
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is AuthLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Verification'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClinicalCard(
                  telemetryState: _errorMessage != null
                      ? ClinicalTelemetryState.attention
                      : ClinicalTelemetryState.monitoring,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Icon
                      Center(
                        child: Container(
                          width: 68,
                          height: 68,
                          decoration: BoxDecoration(
                            gradient: vitality.brandGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.verified_user_rounded,
                              size: 38,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Enter 6-Digit Code',
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),

                      Text(
                        'A 6-digit verification code was sent to:',
                        style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _displayIdentifier,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: vitality.brandPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),

                      // Error Alert Banner
                      if (_errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.errorContainer.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: colorScheme.error.withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.error_outline_rounded, color: colorScheme.error, size: 20),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onErrorContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],

                      // Paste from Clipboard Action Bar
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '6-Digit Security Code',
                              style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          ActionChip(
                            avatar: Icon(Icons.content_paste_rounded, size: 16, color: vitality.brandCyan),
                            label: Text('Paste OTP', style: TextStyle(color: vitality.brandCyan, fontWeight: FontWeight.w700)),
                            onPressed: () => unawaited(_pasteOtpFromClipboard()),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // 6 PIN Digit Input Boxes
                      Row(
                        children: List.generate(6, (index) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: SizedBox(
                                height: 52,
                                child: KeyboardListener(
                                  focusNode: FocusNode(),
                                  onKeyEvent: (event) {
                                    if (event is KeyDownEvent &&
                                        event.logicalKey == LogicalKeyboardKey.backspace) {
                                      if (_pinControllers[index].text.isEmpty && index > 0) {
                                        _focusNodes[index - 1].requestFocus();
                                      }
                                    }
                                  },
                                  child: TextField(
                                    controller: _pinControllers[index],
                                    focusNode: _focusNodes[index],
                                    keyboardType: TextInputType.number,
                                    textAlign: TextAlign.center,
                                    maxLength: 1,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                    decoration: InputDecoration(
                                      counterText: '',
                                      contentPadding: EdgeInsets.zero,
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: colorScheme.outline.withValues(alpha: 0.3),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: vitality.brandCyan,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                    onChanged: (val) => _onDigitChanged(index, val),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 24),

                      // Verify Button
                      ElevatedButton(
                        onPressed: isLoading ? null : _handleVerify,
                        child: isLoading
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Verify & Activate Account',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                      ),
                      const SizedBox(height: 16),

                      // Resend Countdown Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_resendCountdown > 0)
                            Text(
                              'Resend code in ${_resendCountdown}s',
                              style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                            )
                          else
                            TextButton.icon(
                              onPressed: _isResending ? null : _handleResend,
                              icon: _isResending
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(strokeWidth: 1.5),
                                    )
                                  : const Icon(Icons.refresh_rounded, size: 18),
                              label: const Text('Resend Code'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Back to Login Link
                Center(
                  child: TextButton.icon(
                    icon: const Icon(Icons.arrow_back_rounded, size: 18),
                    label: const Text('Back to Login'),
                    onPressed: () => context.go('/auth/login'),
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
