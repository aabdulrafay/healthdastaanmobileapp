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

/// Screen for entering 6-digit reset OTP code and setting a new secure password.
/// Features 6 separate PIN boxes, clipboard auto-paste, and clean email/phone display.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({
    super.key,
    this.userId,
    this.identifier,
  });

  final String? userId;
  final String? identifier;

  @override
  ConsumerState<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final String _internalUserId;

  final List<TextEditingController> _pinControllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _internalUserId = widget.userId ?? widget.identifier ?? '';
  }

  @override
  void dispose() {
    for (final controller in _pinControllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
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

  PasswordValidationResult get _pwValidation =>
      AuthValidator.validatePassword(_newPasswordController.text);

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
            content: Text('6-digit reset code pasted from clipboard.'),
          ),
        );
      }
    } else if (text.isNotEmpty) {
      for (var i = 0; i < text.length && i < 6; i++) {
        _pinControllers[i].text = text[i];
      }
      _focusNodes[text.length.clamp(0, 5)].requestFocus();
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
      }
    }
  }

  Future<void> _handleReset() async {
    setState(() => _errorMessage = null);
    ref.read(authControllerProvider.notifier).clearError();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final code = _otpCode;
    if (!AuthValidator.isValidOtp(code)) {
      setState(() {
        _errorMessage = 'Please enter all 6 digits of the reset code.';
      });
      return;
    }

    if (!_pwValidation.isValid) {
      setState(() {
        _errorMessage = 'Password must meet all 5 security complexity criteria.';
      });
      return;
    }

    try {
      await ref.read(authControllerProvider.notifier).resetPassword(
            userId: _internalUserId.trim(),
            identifier: widget.identifier,
            code: code,
            newPassword: _newPasswordController.text,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF00875A),
            behavior: SnackBarBehavior.floating,
            content: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text('Password reset successfully! Please log in with your new credentials.'),
              ],
            ),
          ),
        );
        context.go('/auth/login');
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.message);
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() => _errorMessage = e.toString());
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
    final pwResult = _pwValidation;

    return Scaffold(
      appBar: AppBar(
        title: const Text('New Password'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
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
                        Center(
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              gradient: vitality.brandGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.password_rounded,
                                size: 36,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Set New Password',
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Enter the 6-digit reset code sent to:',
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

                        // Error Banner
                        if (_errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colorScheme.errorContainer.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: colorScheme.error.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  color: colorScheme.error,
                                  size: 20,
                                ),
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

                        // Paste OTP Bar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '6-Digit Reset Code',
                                style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            ActionChip(
                              avatar: Icon(Icons.content_paste_rounded, size: 16, color: vitality.brandCyan),
                              label: Text('Paste Code', style: TextStyle(color: vitality.brandCyan, fontWeight: FontWeight.w700)),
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
                        const SizedBox(height: 20),

                        // New Password
                        TextFormField(
                          controller: _newPasswordController,
                          obscureText: _obscurePassword,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'New Password *',
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () =>
                                  setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          validator: AuthValidator.validatePasswordField,
                        ),
                        const SizedBox(height: 8),

                        // Password Strength Bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pwResult.score,
                            minHeight: 6,
                            backgroundColor: colorScheme.surfaceContainerHighest,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              pwResult.score <= 0.4
                                  ? const Color(0xFFBA1A1A)
                                  : pwResult.score <= 0.8
                                      ? Colors.amber.shade700
                                      : const Color(0xFF00875A),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Confirm Password
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscureConfirmPassword,
                          decoration: InputDecoration(
                            labelText: 'Confirm Password *',
                            prefixIcon: const Icon(Icons.lock_clock_outlined),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () => setState(
                                () => _obscureConfirmPassword = !_obscureConfirmPassword,
                              ),
                            ),
                          ),
                          validator: (val) {
                            if (val != _newPasswordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        ElevatedButton(
                          onPressed: isLoading ? null : _handleReset,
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
                                  'Update Password',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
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
      ),
    );
  }
}
