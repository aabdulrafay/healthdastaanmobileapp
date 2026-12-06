import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/constants/app_assets.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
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
          () => _errorMessage = context.l10n.requiredName,
        );
        return;
      }
      if (_selectedDob == null) {
        setState(() => _errorMessage = context.l10n.requiredBirthDate);
        return;
      }
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      final rawEmail = _emailController.text.trim();
      final rawPhone = _phoneController.text.trim();
      if (rawEmail.isEmpty && rawPhone.isEmpty) {
        setState(
          () => _errorMessage = context.l10n.requiredEmailOrMobile,
        );
        return;
      }
      if (rawPhone.isNotEmpty &&
          _nationalityCode == 'PK' &&
          !AuthValidator.isValidPhone(rawPhone)) {
        setState(
          () => _errorMessage = context.l10n.invalidPakistaniMobile,
        );
        return;
      }
      if (rawEmail.isNotEmpty && !AuthValidator.isValidEmail(rawEmail)) {
        setState(() => _errorMessage = context.l10n.invalidEmailAddress);
        return;
      }
      setState(() => _currentStep = 2);
    }
  }

  Future<void> _handleRegister() async {
    setState(() => _errorMessage = null);

    if (!_consentAgreed) {
      setState(() {
        _errorMessage = context.l10n.agreePrivacyTerms;
      });
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() {
        _errorMessage = context.l10n.passwordMismatchSentence;
      });
      return;
    }

    if (!_pwValidation.isValid) {
      setState(() {
        _errorMessage = context.l10n.passwordCriteria;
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
        title: Text(context.l10n.mobilePatientRegistration),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignTokens.space20,
            vertical: DesignTokens.space20,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        bottom: DesignTokens.space8,
                      ),
                      child: AppAssets.logoWidget(
                        isDark: isDark,
                        height: 44,
                      ),
                    ),
                  ),

                  // Step Progress Indicator Bar
                  ClinicalCard(
                    padding: const EdgeInsets.all(DesignTokens.space12),
                    child: Row(
                      children: [
                        _StepIndicator(
                          stepNumber: 1,
                          title: context.l10n.mobilePersonal,
                          isActive: _currentStep >= 0,
                          isCurrent: _currentStep == 0,
                        ),
                        const Expanded(child: Divider(indent: 8, endIndent: 8)),
                        _StepIndicator(
                          stepNumber: 2,
                          title: context.l10n.mobileContact,
                          isActive: _currentStep >= 1,
                          isCurrent: _currentStep == 1,
                        ),
                        const Expanded(child: Divider(indent: 8, endIndent: 8)),
                        _StepIndicator(
                          stepNumber: 3,
                          title: context.l10n.mobileSecurity,
                          isActive: _currentStep >= 2,
                          isCurrent: _currentStep == 2,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: DesignTokens.space16),

                  ClinicalCard(
                    telemetryState: _errorMessage != null
                        ? ClinicalTelemetryState.attention
                        : ClinicalTelemetryState.cleared,
                    padding: const EdgeInsets.all(DesignTokens.space20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Error Alert Banner
                        if (_errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(DesignTokens.space12),
                            decoration: BoxDecoration(
                              color: colorScheme.errorContainer.withValues(
                                alpha: 0.7,
                              ),
                              borderRadius: BorderRadius.circular(
                                DesignTokens.radiusMedium,
                              ),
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
                                const SizedBox(width: DesignTokens.space8),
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
                          const SizedBox(height: DesignTokens.space16),
                        ],

                        // STEP 0: Personal Details
                        if (_currentStep == 0) ...[
                          Text(
                            context.l10n.mobilePersonalDetails,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: _givenNameController,
                                  decoration: InputDecoration(
                                    labelText:
                                        context.l10n.mobileFirstNameRequired,
                                    prefixIcon: const Icon(
                                      Icons.person_outline_rounded,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: DesignTokens.space12),
                              Expanded(
                                child: AppTextField(
                                  controller: _familyNameController,
                                  decoration: InputDecoration(
                                    labelText:
                                        context.l10n.mobileLastNameRequired,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: _pickDob,
                                  borderRadius: BorderRadius.circular(
                                    DesignTokens.radiusMedium,
                                  ),
                                  child: InputDecorator(
                                    decoration: InputDecoration(
                                      labelText: context
                                          .l10n
                                          .mobileDateOfBirthRequired,
                                      prefixIcon: const Icon(
                                        Icons.calendar_month_outlined,
                                      ),
                                    ),
                                    child: Text(
                                      _selectedDob != null
                                          ? DateFormat(
                                              'dd MMM yyyy',
                                            ).format(_selectedDob!)
                                          : context.l10n.mobileSelectDob,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: _selectedDob != null
                                            ? colorScheme.onSurface
                                            : colorScheme.outline,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: DesignTokens.space12),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: _selectedGender,
                                  decoration: InputDecoration(
                                    labelText:
                                        context.l10n.mobileGenderRequired,
                                    prefixIcon: const Icon(
                                      Icons.transgender_rounded,
                                    ),
                                  ),
                                  items: [
                                    DropdownMenuItem(
                                      value: 'male',
                                      child: Text(context.l10n.mobileMale),
                                    ),
                                    DropdownMenuItem(
                                      value: 'female',
                                      child: Text(context.l10n.mobileFemale),
                                    ),
                                    DropdownMenuItem(
                                      value: 'other',
                                      child: Text(context.l10n.mobileOther),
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
                          const SizedBox(height: DesignTokens.space20),
                          ElevatedButton(
                            onPressed: _validateStepAndProceed,
                            child: Text(
                              context.l10n.mobileNextContactIdentity,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],

                        // STEP 1: Contact & Identity Credentials
                        if (_currentStep == 1) ...[
                          Text(
                            context.l10n.mobileContactNationalIdentity,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context
                                .l10n
                                .mobileIfYouAlreadyHaveAHealthdastaanAccountEnterYourRegisteredEmailPhoneHere,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.outline,
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _nationalityCode,
                            decoration: InputDecoration(
                              labelText: context.l10n.mobileNationalityRequired,
                              prefixIcon: const Icon(Icons.flag_outlined),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: 'PK',
                                child: Text(context.l10n.mobilePakistanPk),
                              ),
                              DropdownMenuItem(
                                value: 'AE',
                                child: Text(
                                  context.l10n.mobileUnitedArabEmiratesAe,
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'SA',
                                child: Text(context.l10n.mobileSaudiArabiaSa),
                              ),
                              DropdownMenuItem(
                                value: 'GB',
                                child: Text(context.l10n.mobileUnitedKingdomGb),
                              ),
                              DropdownMenuItem(
                                value: 'US',
                                child: Text(context.l10n.mobileUnitedStatesUs),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _nationalityCode = val);
                              }
                            },
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          AppTextField(
                            controller: _phoneController,
                            autocorrect: false,
                            enableSuggestions: false,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: context.l10n.mobileMobilePhoneNumber,
                              hintText: _nationalityCode == 'PK'
                                  ? '03001234567'
                                  : '+923001234567',
                              prefixIcon: Icon(
                                Icons.phone_android_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          AppTextField(
                            controller: _emailController,
                            autocorrect: false,
                            enableSuggestions: false,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: context.l10n.mobileEmailAddress,
                              hintText: 'patient@example.com',
                              prefixIcon: Icon(
                                Icons.alternate_email_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space12),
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
                                  ? context.l10n.mobileNationalIdentityCnic
                                  : context.l10n.mobilePassportNumber,
                              hintText: _nationalityCode == 'PK'
                                  ? '42101-1234567-1'
                                  : context.l10n.mobilePassportOrIdNumber,
                              prefixIcon: const Icon(Icons.badge_outlined),
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () =>
                                      setState(() => _currentStep = 0),
                                  child: Text(context.l10n.mobileBack),
                                ),
                              ),
                              const SizedBox(width: DesignTokens.space12),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton(
                                  onPressed: _validateStepAndProceed,
                                  child: Text(
                                    context.l10n.mobileNextSecurityTerms,
                                    style: const TextStyle(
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
                            context.l10n.mobileSecurityConsent,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context
                                .l10n
                                .mobileEnterYourPasswordOrExistingAccountPasswordIfLinkingAnExistingAccount,
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.outline,
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space12),
                          AppTextField(
                            controller: _passwordController,
                            password: true,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: context.l10n.mobilePasswordRequired,
                              hintText: context.l10n.mobileEnterAccountPassword,
                              prefixIcon: Icon(
                                Icons.lock_outline_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              DesignTokens.radiusSmall,
                            ),
                            child: LinearProgressIndicator(
                              value: pwResult.score,
                              semanticsLabel:
                                  context.l10n.passwordStrengthLabel,
                              minHeight: 6,
                              backgroundColor:
                                  colorScheme.surfaceContainerHighest,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                pwResult.score <= 0.4
                                    ? DesignTokens.paletteOf(context)['danger']!
                                    : pwResult.score <= 0.8
                                    ? DesignTokens.paletteOf(
                                        context,
                                      )['warning']!
                                    : DesignTokens.paletteOf(
                                        context,
                                      )['success']!,
                              ),
                            ),
                          ),
                          const SizedBox(height: DesignTokens.space12),

                          // Confirm Password Field
                          AppTextField(
                            controller: _confirmPasswordController,
                            password: true,
                            decoration: InputDecoration(
                              labelText:
                                  context.l10n.mobileConfirmPasswordRequired,
                              prefixIcon: Icon(
                                Icons.lock_clock_outlined,
                                color: vitality.brandCyan,
                              ),
                            ),
                            validator: (val) {
                              if (val != _passwordController.text) {
                                return context.l10n.passwordMismatch;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: DesignTokens.space12),

                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _consentAgreed,
                            onChanged: (val) =>
                                setState(() => _consentAgreed = val ?? false),
                            title: Text(
                              context
                                  .l10n
                                  .mobileIAcknowledgeDataPrivacyTermsAndGrantHealthdastaanPermissionToManageMyClinicalHealthRecord,
                              style: textTheme.bodySmall,
                            ),
                            controlAffinity: ListTileControlAffinity.leading,
                          ),
                          const SizedBox(height: DesignTokens.space20),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () =>
                                      setState(() => _currentStep = 1),
                                  child: Text(context.l10n.mobileBack),
                                ),
                              ),
                              const SizedBox(width: DesignTokens.space12),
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
                                      : Text(
                                          context
                                              .l10n
                                              .mobileCreatePatientAccount,
                                          style: const TextStyle(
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
              fontSize: DesignTokens.captionSize,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: DesignTokens.captionSize,
            color: color,
            fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
