import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/utils/cnic_input_formatter.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/phr/application/patient_profile_controller.dart';
import 'package:healthdastaan/features/phr/data/models/patient_profile_model.dart';

/// Screen rendering authenticated patient demographics, blood type, and national identity credentials.
class PatientProfileScreen extends ConsumerStatefulWidget {
  const PatientProfileScreen({super.key});

  @override
  ConsumerState<PatientProfileScreen> createState() => _PatientProfileScreenState();
}

class _PatientProfileScreenState extends ConsumerState<PatientProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _familyNameController = TextEditingController();
  final _cnicController = TextEditingController();

  String _selectedBloodType = 'O+';
  String _selectedGender = 'female';
  bool _isEditing = false;
  String? _errorMessage;

  @override
  void dispose() {
    _familyNameController.dispose();
    _cnicController.dispose();
    super.dispose();
  }

  void _populateFields(PatientProfileModel profile) {
    if (!_isEditing) {
      _familyNameController.text = profile.familyName ?? '';
      _selectedGender = profile.gender ?? 'female';
      if (profile.bloodType != null && profile.bloodType!.isNotEmpty) {
        _selectedBloodType = profile.bloodType!;
      }
    }
  }

  Future<void> _handleSaveProfile() async {
    setState(() => _errorMessage = null);
    if (!_formKey.currentState!.validate()) return;

    try {
      await ref.read(patientProfileControllerProvider.notifier).updateDemographics(
            familyName: _familyNameController.text.trim(),
            bloodType: _selectedBloodType,
            gender: _selectedGender,
          );

      if (_cnicController.text.trim().isNotEmpty) {
        await ref
            .read(patientProfileControllerProvider.notifier)
            .addNationalIdentifier(_cnicController.text.trim());
      }

      if (mounted) {
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF00875A),
            behavior: SnackBarBehavior.floating,
            content: Text('Patient demographics updated successfully!'),
          ),
        );
      }
    } on AppException catch (e) {
      if (mounted) {
        if (e.statusCode == 409 || e.errorCode.toUpperCase() == 'CONFLICT' || e.message.toLowerCase().contains('cnic') || e.message.toLowerCase().contains('already exists')) {
          setState(() => _errorMessage = 'A profile with this CNIC already exists. If this is your account, please log in or contact support.');
        } else {
          setState(() => _errorMessage = e.message);
        }
      }
    } on Object catch (e) {
      if (mounted) setState(() => _errorMessage = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(patientProfileControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final userCnic = authState is Authenticated ? authState.user.formattedCnic : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Demographics'),
        actions: [
          IconButton(
            tooltip: _isEditing ? 'Cancel Edit' : 'Edit Profile',
            icon: Icon(_isEditing ? Icons.close_rounded : Icons.edit_outlined),
            onPressed: () {
              setState(() {
                _isEditing = !_isEditing;
                _errorMessage = null;
              });
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(patientProfileControllerProvider.notifier).refresh(),
        child: profileAsync.when(
          loading: () => const ClinicalListShimmer(itemCount: 3),
          error: (err, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppErrorState(
                errorMessage: 'Failed to load patient profile: $err',
                onRetry: () => ref.read(patientProfileControllerProvider.notifier).refresh(),
              ),
            ],
          ),
          data: (profile) {
            _populateFields(profile);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Avatar & Hero Banner
                    AppCard(
                      telemetryState: ClinicalTelemetryState.cleared,
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          ClinicalAvatarImage(
                            initials: profile.initials,
                            size: 60,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.fullName,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'FHIR Patient ID: ${profile.id}',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.outline,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                AppStatusBadge(
                                  label: 'Blood Type: ${profile.bloodType ?? "Not set"}',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Error Alert Banner
                    if (_errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onErrorContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Demographics Form Card
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Clinical Demographics', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 16),

                          // First Name (Read-only)
                          TextFormField(
                            initialValue: profile.givenName,
                            enabled: false,
                            decoration: const InputDecoration(
                              labelText: 'First Name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Last Name
                          TextFormField(
                            controller: _familyNameController,
                            enabled: _isEditing,
                            decoration: const InputDecoration(
                              labelText: 'Last Name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (v) {
                              if (v != null && v.trim().isNotEmpty) {
                                return AuthValidator.validateName(v, label: 'Last Name');
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),

                          // Gender & Blood Type
                          Row(
                            children: [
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
                                  onChanged: _isEditing ? (val) => setState(() => _selectedGender = val!) : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  isExpanded: true,
                                  initialValue: _selectedBloodType,
                                  decoration: const InputDecoration(
                                    labelText: 'Blood Type',
                                    prefixIcon: Icon(Icons.invert_colors_rounded),
                                  ),
                                  items: const [
                                    DropdownMenuItem(value: 'A+', child: Text('A+')),
                                    DropdownMenuItem(value: 'A-', child: Text('A-')),
                                    DropdownMenuItem(value: 'B+', child: Text('B+')),
                                    DropdownMenuItem(value: 'B-', child: Text('B-')),
                                    DropdownMenuItem(value: 'O+', child: Text('O+')),
                                    DropdownMenuItem(value: 'O-', child: Text('O-')),
                                    DropdownMenuItem(value: 'AB+', child: Text('AB+')),
                                    DropdownMenuItem(value: 'AB-', child: Text('AB-')),
                                  ],
                                  onChanged: _isEditing ? (val) => setState(() => _selectedBloodType = val!) : null,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // National Identity Credential Card
                    AppCard(
                      telemetryState: ClinicalTelemetryState.monitoring,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('National Identifiers (CNIC)', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                              const AppStatusBadge(
                                label: 'CNIC Verified',
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (profile.identifiers.isNotEmpty) ...[
                            ...profile.identifiers.map(
                              (id) {
                                final rawVal = id.displayValue;
                                final displayVal = (id.isCnic && rawVal.contains('*') && userCnic != null && userCnic.isNotEmpty)
                                    ? userCnic
                                    : rawVal;

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: colorScheme.surfaceContainer,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.badge_rounded, color: vitality.brandEmerald, size: 20),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              id.isCnic ? 'PAKISTANI CNIC' : id.idType.toUpperCase(),
                                              style: textTheme.labelSmall,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              displayVal,
                                              style: textTheme.titleSmall?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.5,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ] else if (userCnic != null && userCnic.isNotEmpty) ...[
                            Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.badge_rounded, color: vitality.brandEmerald, size: 20),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('PAKISTANI CNIC', style: textTheme.labelSmall),
                                        const SizedBox(height: 2),
                                        Text(
                                          userCnic,
                                          style: textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ] else ...[
                            Text(
                              'No national identity credential linked yet.',
                              style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                            ),
                          ],
                          if (_isEditing) ...[
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _cnicController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [CnicInputFormatter()],
                              decoration: const InputDecoration(
                                labelText: 'Register Pakistani CNIC',
                                hintText: '42101-1234567-1',
                                prefixIcon: Icon(Icons.credit_card_rounded),
                              ),
                              validator: (v) {
                                if (v != null && v.trim().isNotEmpty) {
                                  return AuthValidator.validateNationalId(v);
                                }
                                return null;
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (_isEditing) ...[
                      const SizedBox(height: 24),
                      AppPrimaryButton(
                        onPressed: _handleSaveProfile,
                        label: 'Save Profile Changes',
                        icon: Icons.check_rounded,
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
