import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/utils/auth_validator.dart';
import 'package:healthdastaan/core/utils/cnic_input_formatter.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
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
            content: Text('Patient demographics updated successfully!'),
          ),
        );
      }
    } on AppException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } on Object catch (e) {
      if (mounted) setState(() => _errorMessage = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(patientProfileControllerProvider);
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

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
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(patientProfileControllerProvider.notifier).refresh(),
        child: profileAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (err, stack) => ListView(
            padding: const EdgeInsets.all(24),
            children: [
              ClinicalCard(
                telemetryState: ClinicalTelemetryState.attention,
                child: Column(
                  children: [
                    Icon(Icons.error_outline_rounded, color: colorScheme.error, size: 40),
                    const SizedBox(height: 12),
                    Text('Failed to load profile', style: textTheme.titleSmall),
                    const SizedBox(height: 6),
                    Text(err.toString(), style: textTheme.bodySmall, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.read(patientProfileControllerProvider.notifier).refresh(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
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
                    ClinicalCard(
                      telemetryState: ClinicalTelemetryState.cleared,
                      padding: const EdgeInsets.all(24),
                      child: Row(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              gradient: vitality.brandGradient,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                profile.initials,
                                style: textTheme.titleLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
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
                                ClinicalStatusChip(
                                  label: 'Blood Type: ${profile.bloodType ?? "Not set"}',
                                  type: ClinicalChipType.normal,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Error Alert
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
                    ClinicalCard(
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
                              labelText: 'Given Name (First Name)',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Last Name
                          TextFormField(
                            controller: _familyNameController,
                            enabled: _isEditing,
                            decoration: const InputDecoration(
                              labelText: 'Family Name (Last Name)',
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
                    ClinicalCard(
                      telemetryState: ClinicalTelemetryState.monitoring,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('National Identifiers (CNIC)', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                              const ClinicalStatusChip(
                                label: 'HMAC Peppered',
                                type: ClinicalChipType.normal,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (profile.identifiers.isNotEmpty) ...[
                            ...profile.identifiers.map(
                              (id) => Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: colorScheme.surfaceContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.shield_rounded, color: vitality.brandEmerald, size: 18),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(id.idType.toUpperCase(), style: textTheme.labelSmall),
                                          Text(id.value ?? 'Hashed', style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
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
                      ElevatedButton.icon(
                        onPressed: _handleSaveProfile,
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Save Profile Changes'),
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
