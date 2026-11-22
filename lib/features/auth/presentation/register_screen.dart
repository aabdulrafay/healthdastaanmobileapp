import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/app/theme/theme_provider.dart';
import 'package:healthdastaan/core/constants/app_assets.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/utils/cnic_input_formatter.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:intl/intl.dart';

/// Clinical Patient Registration Screen with rigorous healthcare data validation.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _givenNameController = TextEditingController();
  final _familyNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cnicController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _nationalityCode = 'PK';
  DateTime? _selectedDob;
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
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  PasswordValidationResult get _pwValidation =>
      AuthValidator.validatePassword(_passwordController.text);

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDob ?? DateTime(now.year - 25),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'Select Patient Date of Birth',
    );
    if (picked != null) {
      setState(() => _selectedDob = picked);
    }
  }

  Future<void> _handleRegister() async {
    setState(() => _errorMessage = null);
    ref.read(authControllerProvider.notifier).clearError();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!_pwValidation.isValid) {
      setState(() {
        _errorMessage =
            'Please meet all 5 password security complexity requirements.';
      });
      return;
    }

    if (!_consentAgreed) {
      setState(() {
        _errorMessage =
            'Please acknowledge clinical data consent and privacy terms to continue.';
      });
      return;
    }

    final rawEmail = _emailController.text.trim();
    final rawPhone = _phoneController.text.trim();

    if (rawEmail.isEmpty && rawPhone.isEmpty) {
      setState(() {
        _errorMessage = 'Please provide at least an Email address or Mobile number.';
      });
      return;
    }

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
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
                  ClinicalCard(
                    telemetryState: _errorMessage != null
                        ? ClinicalTelemetryState.attention
                        : ClinicalTelemetryState.cleared,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Card Header
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: vitality.brandGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.person_add_alt_1_rounded,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Create Patient Profile',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Longitudinal Electronic Health Record',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.outline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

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

                        // Nationality Dropdown
                        DropdownButtonFormField<String>(
                          initialValue: _nationalityCode,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Nationality *',
                            prefixIcon: Icon(Icons.public_rounded),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'PK', child: Text('Pakistan (PK)', overflow: TextOverflow.ellipsis)),
                            DropdownMenuItem(value: 'AE', child: Text('United Arab Emirates (AE)', overflow: TextOverflow.ellipsis)),
                            DropdownMenuItem(value: 'SA', child: Text('Saudi Arabia (SA)', overflow: TextOverflow.ellipsis)),
                            DropdownMenuItem(value: 'GB', child: Text('United Kingdom (GB)', overflow: TextOverflow.ellipsis)),
                            DropdownMenuItem(value: 'US', child: Text('United States (US)', overflow: TextOverflow.ellipsis)),
                            DropdownMenuItem(value: 'CA', child: Text('Canada (CA)', overflow: TextOverflow.ellipsis)),
                            DropdownMenuItem(value: 'OTHER', child: Text('Other / International', overflow: TextOverflow.ellipsis)),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _nationalityCode = val);
                          },
                        ),
                        const SizedBox(height: 16),

                        // Name fields: Given Name & Family Name
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _givenNameController,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'First Name *',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'First name required';
                                  }
                                  if (!AuthValidator.isValidName(val)) {
                                    return '2-50 letters only';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _familyNameController,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Last Name *',
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Last name required';
                                  }
                                  if (!AuthValidator.isValidName(val)) {
                                    return '2-50 letters only';
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Mobile Phone
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: _nationalityCode == 'PK'
                                ? 'Mobile Phone (+923001234567)'
                                : 'Mobile Phone (International format)',
                            hintText: _nationalityCode == 'PK'
                                ? '+923001234567 or 03001234567'
                                : '+1234567890',
                            prefixIcon: Icon(
                              Icons.phone_android_rounded,
                              color: vitality.brandCyan,
                            ),
                          ),
                          validator: (val) {
                            if (val != null && val.trim().isNotEmpty) {
                              if (_nationalityCode == 'PK' && !AuthValidator.isValidPhone(val)) {
                                return 'Invalid Pakistani mobile number';
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // Email Address
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: 'Email Address',
                            hintText: 'patient@example.com',
                            prefixIcon: Icon(
                              Icons.alternate_email_rounded,
                              color: vitality.brandCyan,
                            ),
                          ),
                          validator: (val) {
                            if (val != null && val.trim().isNotEmpty) {
                              if (!AuthValidator.isValidEmail(val)) {
                                return 'Enter a valid email address';
                              }
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // CNIC / Passport field
                        TextFormField(
                          controller: _cnicController,
                          keyboardType: _nationalityCode == 'PK'
                              ? TextInputType.number
                              : TextInputType.text,
                          inputFormatters: _nationalityCode == 'PK'
                              ? [CnicInputFormatter()]
                              : [],
                          decoration: InputDecoration(
                            labelText: _nationalityCode == 'PK'
                                ? 'National Identity (CNIC)'
                                : 'National ID / Passport Number',
                            hintText: _nationalityCode == 'PK'
                                ? '42101-1234567-1'
                                : 'Passport or ID number',
                            prefixIcon: const Icon(Icons.badge_outlined),
                          ),
                          validator: (val) => AuthValidator.validateNationalId(
                            val,
                            nationalityCode: _nationalityCode,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Date of Birth & Gender Row
                        Row(
                          children: [
                            // Date of Birth Picker Button
                            Expanded(
                              child: InkWell(
                                onTap: _pickDob,
                                borderRadius: BorderRadius.circular(8),
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Date of Birth',
                                    prefixIcon: Icon(Icons.calendar_month_outlined),
                                  ),
                                  child: Text(
                                    _selectedDob != null
                                        ? DateFormat('dd MMM yyyy').format(_selectedDob!)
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
                            // Gender Dropdown
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                isExpanded: true,
                                initialValue: _selectedGender,
                                decoration: const InputDecoration(
                                  labelText: 'Gender',
                                  prefixIcon: Icon(Icons.transgender_rounded),
                                ),
                                items: const [
                                  DropdownMenuItem(value: 'male', child: Text('Male')),
                                  DropdownMenuItem(value: 'female', child: Text('Female')),
                                  DropdownMenuItem(value: 'other', child: Text('Other')),
                                ],
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedGender = val);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Password Field
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Create Password *',
                            prefixIcon: Icon(Icons.lock_outline_rounded, color: vitality.brandCyan),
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
                        const SizedBox(height: 10),

                        // Password Strength Bar & Label
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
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
                            ),
                            const SizedBox(width: 10),
                            Text(
                              pwResult.strengthLabel,
                              style: textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: pwResult.score <= 0.4
                                    ? const Color(0xFFBA1A1A)
                                    : pwResult.score <= 0.8
                                        ? Colors.amber.shade700
                                        : const Color(0xFF00875A),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Real-time 5-point Security Criteria
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            _CriteriaChip(
                              label: '8+ chars',
                              met: pwResult.hasMinLength,
                            ),
                            _CriteriaChip(
                              label: 'Uppercase (A-Z)',
                              met: pwResult.hasUppercase,
                            ),
                            _CriteriaChip(
                              label: 'Lowercase (a-z)',
                              met: pwResult.hasLowercase,
                            ),
                            _CriteriaChip(
                              label: 'Number (0-9)',
                              met: pwResult.hasNumber,
                            ),
                            _CriteriaChip(
                              label: 'Special (!@#)',
                              met: pwResult.hasSpecialChar,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Confirm Password Field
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
                            if (val != _passwordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        // Consent Checkbox
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          value: _consentAgreed,
                          onChanged: (val) => setState(() => _consentAgreed = val ?? false),
                          title: Text(
                            'I consent to secure digital health record processing under HealthDastaan Clinical Data Privacy Policies.',
                            style: textTheme.bodySmall?.copyWith(color: colorScheme.onSurface),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Submit Button
                        ElevatedButton(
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
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Healthcare provider link
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        'Healthcare Provider or Doctor?',
                        style: textTheme.bodyMedium?.copyWith(color: colorScheme.outline),
                      ),
                      TextButton(
                        onPressed: () => context.push('/auth/register-practitioner'),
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
                  const SizedBox(height: 6),

                  // Already have an account row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already registered?',
                        style: textTheme.bodyMedium?.copyWith(color: colorScheme.outline),
                      ),
                      TextButton(
                        onPressed: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/auth/login');
                          }
                        },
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CriteriaChip extends StatelessWidget {
  const _CriteriaChip({
    required this.label,
    required this.met,
  });

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 13,
          color: met ? vitality.brandEmerald : colorScheme.outline,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            fontSize: 10,
            color: met ? vitality.brandEmerald : colorScheme.outline,
            fontWeight: met ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
