import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/constants/app_assets.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

/// Clinical Authentication Screen for Patients and Practitioners.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _localErrorMessage;
  int _failedAttempts = 0;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool get _isPhoneIdentifier {
    final text = _identifierController.text.trim();
    if (text.isEmpty) return false;
    return text.startsWith('+') || RegExp(r'^[0-9]+$').hasMatch(text);
  }

  Future<void> _showBlockedDialog(String message) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          icon: const Icon(
            Icons.block_rounded,
            color: Color(0xFFBA1A1A),
            size: 36,
          ),
          title: const Text('Account Restricted'),
          content: Text(
            message.isNotEmpty
                ? message
                : 'Your account has been restricted by an administrator.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Dismiss'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Please contact support at support@healthdastaan.com',
                    ),
                  ),
                );
              },
              child: const Text('Contact Support'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showWebPortalDialog({
    required String roleLabel,
    required String portalUrl,
  }) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          icon: const Icon(
            Icons.language_rounded,
            color: Color(0xFF0B3C78),
            size: 36,
          ),
          title: const Text('Web Portal Access Required'),
          content: Text(
            '$roleLabel accounts access HealthDastaan via the dedicated Web Portal. Please sign in or request access at $portalUrl',
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Understood'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleLogin() async {
    setState(() => _localErrorMessage = null);
    ref.read(authControllerProvider.notifier).clearError();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final rawIdentifier = _identifierController.text.trim();
    final password = _passwordController.text;

    // Normalize phone number to international E.164 if entered as phone
    final identifier = AuthValidator.normalizeIdentifier(rawIdentifier);

    try {
      final user = await ref
          .read(authControllerProvider.notifier)
          .login(
            identifier: identifier,
            password: password,
          );

      if (mounted) {
        setState(() => _failedAttempts = 0);

        if (!user.isMobileAllowed) {
          final isAdmin = user.isAdmin;
          final roleLabel = isAdmin ? 'System Administrator' : 'Web Portal';
          final portalUrl = isAdmin
              ? 'admin.healthdastaan.com'
              : 'healthdastaan.com';

          await ref.read(authControllerProvider.notifier).logout();
          if (mounted) {
            await _showWebPortalDialog(
              roleLabel: roleLabel,
              portalUrl: portalUrl,
            );
          }
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF00875A),
            behavior: SnackBarBehavior.floating,
            content: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text('Authentication verified. Welcome to HealthDastaan!'),
              ],
            ),
          ),
        );
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/home');
        }
      }
    } on ForbiddenException catch (e) {
      if (mounted) {
        if (e.errorCode == 'PRACTITIONER_NOT_APPROVED' ||
            e.errorCode == 'PRACTITIONER_REJECTED') {
          final hasApplication = await ref
              .read(authControllerProvider.notifier)
              .hasApplicationSession();
          if (!mounted) return;
          if (hasApplication) {
            context.go('/auth/awaiting-approval');
          } else {
            setState(() => _localErrorMessage = localizedError(context, e));
          }
        } else if (e.errorCode == 'WRONG_PORTAL') {
          setState(() => _localErrorMessage = context.l10n.wrongPortalMobile);
        } else if (e.errorCode == 'PENDING_VERIFICATION') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(localizedError(context, e)),
              action: SnackBarAction(
                label: 'Verify OTP',
                onPressed: () => context.push(
                  Uri(
                    path: '/auth/verify-otp',
                    queryParameters: {'identifier': identifier},
                  ).toString(),
                ),
              ),
            ),
          );
        } else if (e.errorCode == 'ACCOUNT_LOCKED' ||
            e.errorCode == 'ACCOUNT_SUSPENDED') {
          await _showBlockedDialog(localizedError(context, e));
        } else {
          setState(() {
            _failedAttempts++;
            _localErrorMessage = localizedError(context, e);
          });
        }
      }
    } on ServiceUnavailableException catch (e) {
      if (mounted) {
        setState(() {
          _localErrorMessage = localizedError(context, e);
        });
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() {
          _failedAttempts++;
          _localErrorMessage = localizedError(context, e);
        });
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _failedAttempts++;
          _localErrorMessage = localizedError(context, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is AuthLoading;

    // Determine error or banner message from state
    var bannerMessage = _localErrorMessage;
    var isErrorBanner = true;

    if (bannerMessage == null) {
      if (authState is AuthError) {
        bannerMessage = localizedError(context, authState.error);
        isErrorBanner = true;
      } else if (authState is Unauthenticated && authState.message != null) {
        bannerMessage = authState.message;
        isErrorBanner = false;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            onPressed: () {
              ref.read(themeModeProvider.notifier).toggleTheme();
            },
          ),
          const SizedBox(width: 8),
        ],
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
                  // Clinical Card Header & Form
                  ClinicalCard(
                    telemetryState: bannerMessage != null
                        ? (isErrorBanner
                              ? ClinicalTelemetryState.attention
                              : ClinicalTelemetryState.cleared)
                        : ClinicalTelemetryState.monitoring,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Brand Logo
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: AppAssets.logoWidget(
                              isDark: isDark,
                              height: 56,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Clinical Authentication',
                          style: textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Secure access for Patients and Healthcare Practitioners.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.outline,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),

                        // Error / Status Alert Banner
                        if (bannerMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isErrorBanner
                                  ? colorScheme.errorContainer.withAlpha(180)
                                  : vitality.statusClearedBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isErrorBanner
                                    ? colorScheme.error.withAlpha(100)
                                    : vitality.statusClearedText.withAlpha(80),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isErrorBanner
                                      ? Icons.error_outline_rounded
                                      : Icons.check_circle_outline_rounded,
                                  color: isErrorBanner
                                      ? colorScheme.error
                                      : vitality.statusClearedText,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    bannerMessage,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: isErrorBanner
                                          ? colorScheme.onErrorContainer
                                          : vitality.statusClearedText,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],

                        // Warning for failed attempts
                        if (_failedAttempts >= 3) ...[
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFBA1A1A).withAlpha(25),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFBA1A1A).withAlpha(75),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  size: 18,
                                  color: Color(0xFFBA1A1A),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Security Warning: $_failedAttempts failed attempt(s). Account locks after 5 failed attempts.',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: const Color(0xFFBA1A1A),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // Identifier Field (Email or Phone)
                        AppTextField(
                          controller: _identifierController,
                          autocorrect: false,
                          enableSuggestions: false,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [
                            AutofillHints.username,
                            AutofillHints.email,
                            AutofillHints.telephoneNumber,
                          ],
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Email, phone or CNIC',
                            hintText: 'user@example.com or +923001234567',
                            prefixIcon: Icon(
                              _isPhoneIdentifier
                                  ? Icons.phone_android_rounded
                                  : Icons.alternate_email_rounded,
                              color: vitality.brandCyan,
                            ),
                            suffixIcon: _identifierController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(
                                      Icons.clear_rounded,
                                      size: 18,
                                    ),
                                    onPressed: () {
                                      _identifierController.clear();
                                      setState(() {});
                                    },
                                  )
                                : null,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your email or phone number';
                            }
                            final trimmed = value.trim();
                            if (!AuthValidator.isValidIdentifier(trimmed)) {
                              return 'Enter a valid email, phone number or CNIC';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Password Field
                        AppTextField(
                          controller: _passwordController,
                          password: true,
                          autofillHints: const [AutofillHints.password],
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(
                              Icons.key_outlined,
                              color: vitality.brandCyan,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            if (value.length < 8) {
                              return 'Password must be at least 8 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),

                        // Forgot password button
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () async {
                              final raw = _identifierController.text.trim();
                              await context.push(
                                Uri(
                                  path: '/auth/forgot-password',
                                  queryParameters: raw.isNotEmpty
                                      ? {'identifier': raw}
                                      : null,
                                ).toString(),
                              );
                            },
                            child: Text(
                              'Forgot Password?',
                              style: TextStyle(
                                color: vitality.brandCyan,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Lockout info note
                        Row(
                          children: [
                            Icon(
                              Icons.shield_outlined,
                              size: 14,
                              color: colorScheme.outline,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                '5 consecutive failed attempts lock account for 15 minutes.',
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.outline,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        AppPrimaryButton(
                          onPressed: isLoading ? null : _handleLogin,
                          isLoading: isLoading,
                          label: 'Sign In',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Navigation Links: Patient & Doctor Registration
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        "Don't have an account?",
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.outline,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/auth/register'),
                        child: Text(
                          'Register as Patient',
                          style: TextStyle(
                            color: vitality.brandCyan,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '|',
                        style: TextStyle(color: colorScheme.outline),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.push('/auth/register-practitioner'),
                        child: Text(
                          'Register as Doctor',
                          style: TextStyle(
                            color: vitality.brandPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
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
