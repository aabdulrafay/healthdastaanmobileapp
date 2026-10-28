import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/utils/cnic_input_formatter.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';

/// Clinical Healthcare Practitioner Registration Screen for doctors, psychiatrists,
/// psychologists, and clinical healthcare providers.
class RegisterPractitionerScreen extends ConsumerStatefulWidget {
  const RegisterPractitionerScreen({super.key});

  @override
  ConsumerState<RegisterPractitionerScreen> createState() =>
      _RegisterPractitionerScreenState();
}

class _RegisterPractitionerScreenState
    extends ConsumerState<RegisterPractitionerScreen> {
  final _formKey = GlobalKey<FormState>();

  final _givenNameController = TextEditingController();
  final _familyNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cnicController = TextEditingController();
  final _licenseNumberController = TextEditingController();
  final _authorityController = TextEditingController(text: 'PMDC');
  final _qualificationController = TextEditingController();
  final _bioController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _selectedCategory = 'psychiatrist';
  final _nationalityCode = 'PK';
  String _registrationCountry = 'PK';
  String _selectedGender = 'male';
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _consentAgreed = false;
  String? _errorMessage;

  @override
  void dispose() {
    _givenNameController.dispose();
    _familyNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cnicController.dispose();
    _licenseNumberController.dispose();
    _authorityController.dispose();
    _qualificationController.dispose();
    _bioController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  PasswordValidationResult get _pwValidation =>
      AuthValidator.validatePassword(_passwordController.text);

  Future<void> _handleRegister() async {
    setState(() => _errorMessage = null);
    ref.read(authControllerProvider.notifier).clearError();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_pwValidation.isValid) {
      setState(() {
        _errorMessage =
            'Please satisfy all 5 password security complexity requirements.';
      });
      return;
    }

    if (!_consentAgreed) {
      setState(() {
        _errorMessage =
            'Please verify and accept the Clinical Ethics and Practitioner Terms to continue.';
      });
      return;
    }

    final rawEmail = _emailController.text.trim();
    final rawPhone = _phoneController.text.trim();

    if (rawEmail.isEmpty && rawPhone.isEmpty) {
      setState(() {
        _errorMessage =
            'Please provide at least an Email address or Mobile number.';
      });
      return;
    }

    final normalizedPhone = rawPhone.isNotEmpty
        ? AuthValidator.normalizePhone(rawPhone)
        : null;

    try {
      final userId = await ref
          .read(authControllerProvider.notifier)
          .registerPractitioner(
            password: _passwordController.text,
            registrationNumber: _licenseNumberController.text.trim(),
            category: _selectedCategory,
            givenName: _givenNameController.text.trim(),
            familyName: _familyNameController.text.trim(),
            nationalityCode: _nationalityCode,
            registrationCountry: _registrationCountry,
            registrationAuthority: _authorityController.text.trim().isNotEmpty
                ? _authorityController.text.trim()
                : 'PMDC',
            qualification: _qualificationController.text.trim().isNotEmpty
                ? _qualificationController.text.trim()
                : null,
            bio: _bioController.text.trim().isNotEmpty
                ? _bioController.text.trim()
                : null,
            email: rawEmail.isNotEmpty ? rawEmail : null,
            phone: normalizedPhone,
            cnic: _cnicController.text.trim().isNotEmpty
                ? _cnicController.text.trim()
                : null,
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
        setState(() => _errorMessage = e.message);
      }
    } on Object catch (e) {
      if (mounted) {
        setState(() => _errorMessage = 'Registration failed: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is AuthLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Practitioner Registration'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/auth/login');
            }
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Card
                    ClinicalCard(
                      telemetryState: ClinicalTelemetryState.monitoring,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: vitality.brandPrimary.withAlpha(25),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.medical_services_rounded,
                              color: vitality.brandPrimary,
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Practitioner Credentialing',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Register as a licensed clinician or link with your existing patient account.',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.outline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Error Banner
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFBA1A1A).withAlpha(20),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFBA1A1A).withAlpha(80),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: Color(0xFFBA1A1A),
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: textTheme.bodySmall?.copyWith(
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

                    // Section: Medical Credentials
                    Text(
                      '1. Medical Credentials & Licensing',
                      style: textTheme.titleSmall?.copyWith(
                        color: vitality.brandPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Medical Specialty Category Dropdown
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: _selectedCategory,
                      decoration: InputDecoration(
                        labelText: 'Practitioner Specialty *',
                        prefixIcon: Icon(
                          Icons.category_rounded,
                          color: vitality.brandCyan,
                        ),
                      ),
                      items: AuthValidator.practitionerCategories.entries
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(
                                e.value,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedCategory = val);
                        }
                      },
                      validator: AuthValidator.validateCategory,
                    ),
                    const SizedBox(height: 14),

                    // License / Council Registration Number
                    TextFormField(
                      controller: _licenseNumberController,
                      decoration: InputDecoration(
                        labelText: 'Registration / License Number *',
                        hintText: 'e.g. 12345-P or PMDC-XXXXX',
                        prefixIcon: Icon(
                          Icons.badge_rounded,
                          color: vitality.brandCyan,
                        ),
                      ),
                      validator: AuthValidator.validateRegistrationNumber,
                    ),
                    const SizedBox(height: 14),

                    // Registration Authority & Country Row
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: _authorityController,
                            decoration: InputDecoration(
                              labelText: 'Authority',
                              hintText: 'e.g. PMDC, GMC',
                              prefixIcon: Icon(
                                Icons.account_balance_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _registrationCountry,
                            decoration: InputDecoration(
                              labelText: 'Country',
                              prefixIcon: Icon(
                                Icons.flag_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'PK',
                                child: Text('PK (Pakistan)'),
                              ),
                              DropdownMenuItem(
                                value: 'AE',
                                child: Text('AE (UAE)'),
                              ),
                              DropdownMenuItem(
                                value: 'US',
                                child: Text('US (United States)'),
                              ),
                              DropdownMenuItem(
                                value: 'GB',
                                child: Text('GB (United Kingdom)'),
                              ),
                              DropdownMenuItem(
                                value: 'CA',
                                child: Text('CA (Canada)'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _registrationCountry = val);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Qualification & Degrees
                    TextFormField(
                      controller: _qualificationController,
                      decoration: InputDecoration(
                        labelText: 'Degrees / Qualifications',
                        hintText: 'e.g. MBBS, FCPS (Psychiatry), MPhil',
                        prefixIcon: Icon(
                          Icons.school_rounded,
                          color: vitality.brandCyan,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Professional Bio
                    TextFormField(
                      controller: _bioController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        labelText: 'Professional Bio',
                        hintText: 'Summary of clinical focus and clinical experience...',
                        prefixIcon: Icon(
                          Icons.description_rounded,
                          color: vitality.brandCyan,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Section: Practitioner Demographics
                    Text(
                      '2. Personal & Contact Information',
                      style: textTheme.titleSmall?.copyWith(
                        color: vitality.brandPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Given Name & Family Name Row
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _givenNameController,
                            decoration: InputDecoration(
                              labelText: 'First Name *',
                              prefixIcon: Icon(
                                Icons.person_outline_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                            validator: (v) =>
                                AuthValidator.validateName(v, label: 'First Name'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _familyNameController,
                            decoration: InputDecoration(
                              labelText: 'Last Name',
                              prefixIcon: Icon(
                                Icons.person_outline_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Email Field
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email Address',
                        hintText: 'doctor@hospital.org',
                        prefixIcon: Icon(
                          Icons.alternate_email_rounded,
                          color: vitality.brandCyan,
                        ),
                      ),
                      validator: (v) {
                        if (v != null && v.trim().isNotEmpty) {
                          return AuthValidator.validateEmail(v);
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // Phone Field
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Mobile Phone Number',
                        hintText: '+923001234567 or 03001234567',
                        prefixIcon: Icon(
                          Icons.phone_android_rounded,
                          color: vitality.brandCyan,
                        ),
                      ),
                      validator: (v) {
                        if (v != null && v.trim().isNotEmpty) {
                          return AuthValidator.validatePhone(v);
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    // National ID & Gender Row
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            controller: _cnicController,
                            inputFormatters: [
                              if (_nationalityCode == 'PK')
                                CnicInputFormatter(),
                            ],
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'CNIC / National ID',
                              hintText: _nationalityCode == 'PK'
                                  ? '42101-1234567-1'
                                  : 'Passport ID',
                              prefixIcon: Icon(
                                Icons.credit_card_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                            validator: (v) => AuthValidator.validateNationalId(
                              v,
                              nationalityCode: _nationalityCode,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _selectedGender,
                            decoration: InputDecoration(
                              labelText: 'Gender',
                              prefixIcon: Icon(
                                Icons.transgender_rounded,
                                color: vitality.brandCyan,
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'male', child: Text('Male')),
                              DropdownMenuItem(value: 'female', child: Text('Female')),
                              DropdownMenuItem(value: 'other', child: Text('Other')),
                              DropdownMenuItem(value: 'unknown', child: Text('Prefer not')),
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
                    const SizedBox(height: 24),

                    // Section: Security Credentials
                    Text(
                      '3. Security Credentials',
                      style: textTheme.titleSmall?.copyWith(
                        color: vitality.brandPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'If linking an existing Patient account, provide your current account password.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Password Field
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'Password *',
                        prefixIcon: Icon(
                          Icons.lock_outline_rounded,
                          color: vitality.brandCyan,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: colorScheme.outline,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                      ),
                      validator: AuthValidator.validatePasswordField,
                    ),
                    const SizedBox(height: 8),

                    // Password Telemetry Checklist
                    LinearProgressIndicator(
                      value: _pwValidation.score,
                      backgroundColor: colorScheme.surfaceContainerHighest,
                      color: _pwValidation.isValid
                          ? const Color(0xFF00875A)
                          : vitality.brandPrimary,
                      minHeight: 4,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Strength: ${_pwValidation.strengthLabel}',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                        Text(
                          r'8+ chars • Aa • 123 • @#$',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Confirm Password Field
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirmPassword,
                      decoration: InputDecoration(
                        labelText: 'Confirm Password *',
                        prefixIcon: Icon(
                          Icons.lock_clock_outlined,
                          color: vitality.brandCyan,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: colorScheme.outline,
                          ),
                          onPressed: () => setState(
                            () => _obscureConfirmPassword =
                                !_obscureConfirmPassword,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm your password';
                        }
                        if (value != _passwordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),

                    // Terms & Ethics Checkbox
                    CheckboxListTile(
                      value: _consentAgreed,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        'I attest that I am a licensed healthcare professional and agree to the HealthDastaan Clinical Code of Conduct & Terms.',
                        style: textTheme.bodySmall,
                      ),
                      onChanged: (val) =>
                          setState(() => _consentAgreed = val ?? false),
                    ),
                    const SizedBox(height: 24),

                    // Submit Button
                    ElevatedButton(
                      onPressed: isLoading ? null : _handleRegister,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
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
                              'Register Practitioner Credentials',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                    ),
                    const SizedBox(height: 16),

                    // Dual Role Info Banner
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest.withAlpha(80),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: vitality.brandPrimary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Dual-Role Account: If you already have a patient account with this email/phone, your doctor profile will be automatically linked.',
                              style: textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Alternates
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Registering as a patient? ',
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
                      ],
                    ),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Already registered? ',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.outline,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go('/auth/login'),
                          child: Text(
                            'Sign In',
                            style: TextStyle(
                              color: vitality.brandCyan,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
