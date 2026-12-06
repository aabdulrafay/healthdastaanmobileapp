import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/constants/app_assets.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/utils/cnic_input_formatter.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:intl/intl.dart';

/// Clinical Patient Registration Screen with 3-step progressive disclosure wizard.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  int _currentStep =
      0; // 0: Personal, 1: Contact & Identity, 2: Security & Consent

  final _givenNameController = TextEditingController();
  final _familyNameController = TextEditingController();
  DateTime? _selectedDob;
  String _selectedGender = 'male';

  String _nationalityCode = 'PK';
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cnicController = TextEditingController();

  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _consentAgreed = false;

  String? _errorMessage;

  @override
  void dispose() {
    _givenNameController.dispose();
    _familyNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cnicController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  PasswordValidationResult get _pwValidation =>
      AuthValidator.validatePassword(_passwordController.text);

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final hundredYearsAgo = DateTime(now.year - 110);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20),
      firstDate: hundredYearsAgo,
      lastDate: now,
    );
    if (picked != null) {
      setState(() => _selectedDob = picked);
    }
  }

  void _validateStepAndProceed() {
    setState(() => _errorMessage = null);

    if (_currentStep == 0) {
      if (_givenNameController.text.trim().isEmpty ||
          _familyNameController.text.trim().isEmpty) {
        setState(
          () => _errorMessage = 'Please enter both First Name and Last Name.',
        );
        return;
      }
      if (_selectedDob == null) {
        setState(() => _errorMessage = 'Please select your Date of Birth.');
        return;
      }
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      final rawEmail = _emailController.text.trim();
      final rawPhone = _phoneController.text.trim();
      if (rawEmail.isEmpty && rawPhone.isEmpty) {
        setState(
          () => _errorMessage =
              'Please provide at least an Email address or Mobile number.',
        );
        return;
      }
      if (rawPhone.isNotEmpty &&
          _nationalityCode == 'PK' &&
          !AuthValidator.isValidPhone(rawPhone)) {
        setState(
          () => _errorMessage =
              'Please enter a valid Pakistani mobile number (e.g. 03001234567).',
        );
        return;
      }
      if (rawEmail.isNotEmpty && !AuthValidator.isValidEmail(rawEmail)) {
        setState(() => _errorMessage = 'Please enter a valid Email address.');
        return;
      }
      setState(() => _currentStep = 2);
    }
  }

  Future<void> _handleRegister() async {
    setState(() => _errorMessage = null);

    if (!_consentAgreed) {
      setState(() {
        _errorMessage =
            'Please acknowledge clinical data consent and privacy terms to continue.';
      });
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _errorMessage = 'Passwords do not match.';
      });
      return;
    }

    if (!_pwValidation.isValid) {
      setState(() {
        _errorMessage =
            'Password must meet all 5 security complexity criteria.';
      });
      return;
    }

    final rawEmail = _emailController.text.trim();
    final rawPhone = _phoneController.text.trim();
    final normalizedPhone = rawPhone.isNotEmpty
        ? AuthValidator.normalizePhone(rawPhone)
        : null;

    try {
      final dobFormatted = _selectedDob != null
          ? DateFormat('yyyy-MM-dd').format(_selectedDob!)
          : null;

      final userId = await ref
          .read(authControllerProvider.notifier)
          .registerPatient(
            password: _passwordController.text,
            givenName: _givenNameController.text.trim(),
            familyName: _familyNameController.text.trim(),
            nationalityCode: _nationalityCode,
            email: rawEmail.isNotEmpty ? rawEmail : null,
            phone: normalizedPhone,
            cnic: _cnicController.text.trim().isNotEmpty
                ? _cnicController.text.trim()
                : null,
            dob: dobFormatted,
            gender: _selectedGender,
            acceptedTerms: _consentAgreed,
          );

      if (mounted) {
        final identifier = normalizedPhone ?? rawEmail;
        await context.push(
          Uri(
            path: '/auth/verify-otp',
            queryParameters: {
              'userId': userId,
              'identifier': identifier,
            },
          ).toString(),
        );
      }
    } on AppException catch (e) {
      if (mounted) {
        setState(() => _errorMessage = localizedError(context, e));
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() => _errorMessage = localizedError(context, e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is AuthLoading;

    final pwResult = _pwValidation;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Registration'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppAssets.logoWidget(
                        isDark: isDark,
                        height: 44,
                      ),
                    ),
                  ),

                  // Step Progress Indicator Bar
                  ClinicalCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        _StepIndicator(
                          stepNumber: 1,
                          title: 'Personal',
                          isActive: _currentStep >= 0,
                          isCurrent: _currentStep == 0,
                        ),
                        const Expanded(child: Divider(indent: 8, endIndent: 8)),
                        _StepIndicator(
                          stepNumber: 2,
                          title: 'Contact',
                          isActive: _currentStep >= 1,
                          isCurrent: _currentStep == 1,
                        ),
                        const Expanded(child: Divider(indent: 8, endIndent: 8)),
                        _StepIndicator(
                          stepNumber: 3,
                          title: 'Security',
                          isActive: _currentStep >= 2,
                          isCurrent: _currentStep == 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  ClinicalCard(
                    telemetryState: _errorMessage != null
                        ? ClinicalTelemetryState.attention
                        : ClinicalTelemetryState.cleared,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Error Alert Banner
                        if (_errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colorScheme.errorContainer.withValues(
                                alpha: 0.7,
                              ),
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
                                const SizedBox(width: 8),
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
                          const SizedBox(height: 16),
                        ],

                        // STEP 0: Personal Details
                        if (_currentStep == 0) ...[
                          Text(
                            'Personal Details',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: _givenNameController,
                                  decoration: const InputDecoration(
                                    labelText: 'First Name *',
                                    prefixIcon: Icon(
                                      Icons.person_outline_rounded,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AppTextField(
                                  controller: _familyNameController,
                                  decoration: const InputDecoration(
                                    labelText: 'Last Name *',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: _pickDob,
                                  borderRadius: BorderRadius.circular(8),
                                  child: InputDecorator(
                                    decoration: const InputDecoration(
                                      labelText: 'Date of Birth *',
                                      prefixIcon: Icon(
                                        Icons.calendar_month_outlined,
                                      ),
                                    ),
                                    child: Text(
                                      _selectedDob != null
                                          ? DateFormat(
                                              'dd MMM yyyy',
                                            ).format(_selectedDob!)
                                          : 'Select DOB',
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: _selectedDob != null
                                            ? colorScheme.onSurface
                                            : colorScheme.outline,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: _selectedGender,
                                  decoration: const InputDecoration(
                                    labelText: 'Gender *',
                                    prefixIcon: Icon(Icons.transgender_rounded),
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'male',
                                      child: Text('Male'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'female',
                                      child: Text('Female'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'other',
                                      child: Text('Other'),
                                    ),
                                  ],
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _selectedGender = val);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: _validateStepAndProceed,
                            child: const Text(
                              'Next: Contact & Identity',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],

                        // STEP 1: Contact & Identity Credentials
                        if (_currentStep == 1) ...[
                          Text(
                            'Contact & National Identity',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'If you already have a HealthDastaan account, enter your registered Email/Phone here.',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.outline,
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _nationalityCode,
                            decoration: const InputDecoration(
                              labelText: 'Nationality *',
                              prefixIcon: Icon(Icons.flag_outlined),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'PK',
                                child: Text('Pakistan (PK)'),
                              ),
                              DropdownMenuItem(
                                value: 'AE',
                                child: Text('United Arab Emirates (AE)'),
                              ),
                              DropdownMenuItem(
                                value: 'SA',
                                child: Text('Saudi Arabia (SA)'),
                              ),
                              DropdownMenuItem(
                                value: 'GB',
                                child: Text('United Kingdom (GB)'),
                              ),
                              DropdownMenuItem(
                                value: 'US',
                                child: Text('United States (US)'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _nationalityCode = val);
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          AppTextField(
                            controller: _phoneController,
                            autocorrect: false,
                            enableSuggestions: false,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: 'Mobile Phone Number',
                              hintText: _nationalityCode == 'PK'
                                  ? '03001234567'
                                  : '+923001234567',
                              prefixIcon: Icon(
                                Icons.phone_android_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          AppTextField(
                            controller: _emailController,
                            autocorrect: false,
                            enableSuggestions: false,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: 'Email Address',
                              hintText: 'patient@example.com',
                              prefixIcon: Icon(
                                Icons.alternate_email_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          AppTextField(
                            controller: _cnicController,
                            autocorrect: false,
                            enableSuggestions: false,
                            keyboardType: _nationalityCode == 'PK'
                                ? TextInputType.number
                                : TextInputType.text,
                            inputFormatters: _nationalityCode == 'PK'
                                ? [CnicInputFormatter()]
                                : [],
                            decoration: InputDecoration(
                              labelText: _nationalityCode == 'PK'
                                  ? 'National Identity (CNIC)'
                                  : 'Passport Number',
                              hintText: _nationalityCode == 'PK'
                                  ? '42101-1234567-1'
                                  : 'Passport or ID number',
                              prefixIcon: const Icon(Icons.badge_outlined),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () =>
                                      setState(() => _currentStep = 0),
                                  child: const Text('Back'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton(
                                  onPressed: _validateStepAndProceed,
                                  child: const Text(
                                    'Next: Security & Terms',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],

                        // STEP 2: Password, Strength, & Terms
                        if (_currentStep == 2) ...[
                          Text(
                            'Security & Consent',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Enter your password (or existing account password if linking an existing account).',
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.outline,
                            ),
                          ),
                          const SizedBox(height: 12),
                          AppTextField(
                            controller: _passwordController,
                            password: true,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: 'Password *',
                              hintText: 'Enter account password',
                              prefixIcon: Icon(
                                Icons.lock_outline_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: pwResult.score,
                              minHeight: 6,
                              backgroundColor:
                                  colorScheme.surfaceContainerHighest,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                pwResult.score <= 0.4
                                    ? const Color(0xFFBA1A1A)
                                    : pwResult.score <= 0.8
                                    ? Colors.amber.shade700
                                    : const Color(0xFF00875A),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Confirm Password Field
                          AppTextField(
                            controller: _confirmPasswordController,
                            password: true,
                            decoration: InputDecoration(
                              labelText: 'Confirm Password *',
                              prefixIcon: Icon(
                                Icons.lock_clock_outlined,
                                color: vitality.brandCyan,
                              ),
                            ),
                            validator: (val) {
                              if (val != _passwordController.text) {
                                return 'Passwords do not match';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _consentAgreed,
                            onChanged: (val) =>
                                setState(() => _consentAgreed = val ?? false),
                            title: Text(
                              'I acknowledge data privacy terms and grant HealthDastaan permission to manage my clinical health record.',
                              style: textTheme.bodySmall,
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () =>
                                      setState(() => _currentStep = 1),
                                  child: const Text('Back'),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton(
                                  onPressed: isLoading ? null : _handleRegister,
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
                                          'Create Patient Account',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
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

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({
    required this.stepNumber,
    required this.title,
    required this.isActive,
    required this.isCurrent,
  });

  final int stepNumber;
  final String title;
  final bool isActive;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final colorScheme = Theme.of(context).colorScheme;

    final color = isCurrent
        ? vitality.brandCyan
        : (isActive
              ? vitality.brandPrimary
              : colorScheme.outline.withValues(alpha: 0.5));

    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: color,
          child: Text(
            '$stepNumber',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: color,
            fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
