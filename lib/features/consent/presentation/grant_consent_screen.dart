import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/consent/application/grant_consent_controller.dart';
import 'package:healthdastaan/features/consent/application/shared_patients_controller.dart';
import 'package:intl/intl.dart';

/// Form screen allowing patients to grant time-bound and purpose-restricted clinical consent.
/// Features an HCI-focused Searchable Practitioner/Facility Selector Modal.
class GrantConsentScreen extends ConsumerStatefulWidget {
  const GrantConsentScreen({super.key});

  @override
  ConsumerState<GrantConsentScreen> createState() => _GrantConsentScreenState();
}

class _GrantConsentScreenState extends ConsumerState<GrantConsentScreen> {
  final _formKey = GlobalKey<FormState>();

  String _granteeType = 'practitioner';
  final _granteeIdController = TextEditingController();
  String? _selectedGranteeName;

  String _dataType = 'all';
  String _accessType = 'read';
  String _purpose = 'treatment';
  DateTime _periodEnd = DateTime.now().add(const Duration(days: 7));
  final _notesController = TextEditingController();

  String? _errorMessage;

  @override
  void dispose() {
    _granteeIdController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectExpiryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _periodEnd,
      firstDate: now.add(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 3650)),
    );
    if (picked != null) {
      setState(() => _periodEnd = picked);
    }
  }

  void _showGranteeSearchModal() {
    if (_granteeType == 'organization') {
      final orgIdCtrl = TextEditingController(text: _granteeIdController.text);
      unawaited(
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Enter Organization ID'),
            content: TextField(
              controller: orgIdCtrl,
              decoration: const InputDecoration(
                labelText: 'Verified Organization UUID',
                hintText: 'e.g. 550e8400-e29b-41d4-a716-446655440000',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _granteeIdController.text = orgIdCtrl.text.trim();
                    _selectedGranteeName = orgIdCtrl.text.trim();
                  });
                  Navigator.of(ctx).pop();
                },
                child: const Text('Select'),
              ),
            ],
          ),
        ),
      );
      return;
    }

    final searchController = TextEditingController();
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (modalCtx) {
          return Consumer(
            builder: (ctx, modalRef, _) {
              final dirAsync = modalRef.watch(directoryPractitionersProvider);
              return StatefulBuilder(
                builder: (ctx, setModalState) {
                  return Padding(
                    padding: EdgeInsets.only(
                      top: 20,
                      left: 20,
                      right: 20,
                      bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Select Approved Doctor',
                              style: Theme.of(ctx).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            IconButton(
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => Navigator.of(ctx).pop(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: searchController,
                          decoration: const InputDecoration(
                            hintText: 'Search by Doctor name or specialty...',
                            prefixIcon: Icon(Icons.search_rounded),
                          ),
                          onChanged: (_) => setModalState(() {}),
                        ),
                        const SizedBox(height: 16),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 280),
                          child: dirAsync.when(
                            loading: () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            error: (err, _) => AppErrorState(
                              errorMessage: localizedError(context, err),
                              onRetry: () => modalRef.invalidate(
                                directoryPractitionersProvider,
                              ),
                            ),
                            data: (practitioners) {
                              final q = searchController.text
                                  .toLowerCase()
                                  .trim();
                              final filtered = practitioners.where((p) {
                                if (q.isEmpty) return true;
                                return p.fullName.toLowerCase().contains(q) ||
                                    p.category.toLowerCase().contains(q);
                              }).toList();
                              if (filtered.isEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.all(24),
                                  child: Center(
                                    child: Text(
                                      'No approved practitioners found.',
                                    ),
                                  ),
                                );
                              }
                              return ListView.builder(
                                shrinkWrap: true,
                                itemCount: filtered.length,
                                itemBuilder: (ctx, index) {
                                  final item = filtered[index];
                                  return ListTile(
                                    minVerticalPadding: 12,
                                    title: Text(
                                      item.fullName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${item.category} • ${item.registrationNumber ?? 'Verified'}',
                                    ),
                                    trailing: const Icon(
                                      Icons.chevron_right_rounded,
                                    ),
                                    onTap: () {
                                      setState(() {
                                        _granteeIdController.text = item.id;
                                        _selectedGranteeName = item.fullName;
                                      });
                                      Navigator.of(ctx).pop();
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _submitGrant() async {
    setState(() => _errorMessage = null);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      final res = await ref
          .read(grantConsentControllerProvider.notifier)
          .grantConsent(
            granteeType: _granteeType,
            granteeId: _granteeIdController.text.trim(),
            dataType: _dataType,
            accessType: _accessType,
            purpose: _purpose,
            periodEnd: _periodEnd.toIso8601String(),
            notes: _notesController.text.trim(),
          );

      if (res != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF00875A),
            behavior: SnackBarBehavior.floating,
            content: Row(
              children: [
                Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                SizedBox(width: 10),
                Text('Consent policy granted successfully.'),
              ],
            ),
          ),
        );
        context.pop();
      }
    } on AppException catch (e) {
      if (mounted) {
        if (e.statusCode == 404) {
          setState(
            () => _errorMessage =
                'Selected practitioner is not currently registered in the live database. In local demo mode, please use verified practitioner credentials or register a doctor account first.',
          );
        } else {
          setState(() => _errorMessage = localizedError(context, e));
        }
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
    final grantState = ref.watch(grantConsentControllerProvider);
    final isLoading = grantState is AsyncLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grant New Access Consent'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClinicalCard(
                telemetryState: _errorMessage != null
                    ? ClinicalTelemetryState.attention
                    : ClinicalTelemetryState.cleared,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.shield_outlined,
                          color: vitality.brandEmerald,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Patient Privacy Authorization',
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Server-enforced access boundary with cryptographic auditing',
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.outline,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: colorScheme.onErrorContainer),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // 1. Grantee Type Choice
              Text(
                'Target Grantee Type',
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Practitioner')),
                      selected: _granteeType == 'practitioner',
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _granteeType = 'practitioner';
                            _granteeIdController.clear();
                            _selectedGranteeName = null;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(
                        child: Text('Institution / Facility'),
                      ),
                      selected: _granteeType == 'organization',
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _granteeType = 'organization';
                            _granteeIdController.clear();
                            _selectedGranteeName = null;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // 2. Searchable Grantee Selection Field
              InkWell(
                onTap: _showGranteeSearchModal,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: _granteeType == 'practitioner'
                        ? 'Select Doctor / Practitioner *'
                        : 'Select Facility / Institution *',
                    prefixIcon: Icon(
                      _granteeType == 'practitioner'
                          ? Icons.badge_outlined
                          : Icons.business_outlined,
                    ),
                    suffixIcon: const Icon(Icons.search_rounded),
                  ),
                  child: Text(
                    _selectedGranteeName ??
                        'Tap to search & select ${_granteeType == 'practitioner' ? 'Doctor' : 'Facility'}',
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: _selectedGranteeName != null
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: _selectedGranteeName != null
                          ? colorScheme.onSurface
                          : colorScheme.outline,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Hidden text field holding actual UUID validator
              Visibility(
                visible: false,
                maintainState: true,
                child: TextFormField(
                  controller: _granteeIdController,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Please select a valid grantee';
                    }
                    return null;
                  },
                ),
              ),

              // 3. Clinical Data Scope
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _dataType,
                decoration: const InputDecoration(
                  labelText: 'Clinical Data Scope',
                  prefixIcon: Icon(Icons.folder_special_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'all',
                    child: Text('All Clinical Records'),
                  ),
                  DropdownMenuItem(
                    value: 'vitals',
                    child: Text('Vital Signs & Telemetry'),
                  ),
                  DropdownMenuItem(
                    value: 'allergies',
                    child: Text('Allergies & Intolerances'),
                  ),
                  DropdownMenuItem(
                    value: 'conditions',
                    child: Text('Diagnoses & Active Conditions'),
                  ),
                  DropdownMenuItem(
                    value: 'medications',
                    child: Text('Medications'),
                  ),
                  DropdownMenuItem(
                    value: 'labs',
                    child: Text('Laboratory Diagnostic Reports'),
                  ),
                  DropdownMenuItem(
                    value: 'documents',
                    child: Text('Clinical Attachments'),
                  ),
                  DropdownMenuItem(
                    value: 'mental_health',
                    child: Text('Mental Health Screening'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _dataType = val);
                },
              ),
              const SizedBox(height: 18),

              // 3b. Access Type (Read vs Write)
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _accessType,
                decoration: const InputDecoration(
                  labelText: 'Access Type',
                  prefixIcon: Icon(Icons.lock_open_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'read',
                    child: Text('Read Only (View Records)'),
                  ),
                  DropdownMenuItem(
                    value: 'write',
                    child: Text('Write (Submit Clinic Records)'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _accessType = val);
                },
              ),
              const SizedBox(height: 18),

              // 4. Authorized Purpose
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _purpose,
                decoration: const InputDecoration(
                  labelText: 'Authorized Purpose',
                  prefixIcon: Icon(Icons.verified_outlined),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'treatment',
                    child: Text('Medical Treatment'),
                  ),
                  DropdownMenuItem(
                    value: 'care_coordination',
                    child: Text('Care Team Coordination'),
                  ),
                  DropdownMenuItem(
                    value: 'ai_recommendation',
                    child: Text('AI Diagnostic Recommendation'),
                  ),
                  DropdownMenuItem(
                    value: 'emergency_access',
                    child: Text('Emergency Access'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _purpose = val);
                },
              ),
              const SizedBox(height: 18),

              // 5. Expiry Date Picker
              InkWell(
                onTap: _selectExpiryDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Consent Expiry Date',
                    prefixIcon: Icon(Icons.calendar_month_rounded),
                    suffixIcon: Icon(Icons.edit_calendar_rounded),
                  ),
                  child: Text(
                    DateFormat('dd MMMM yyyy').format(_periodEnd),
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // 6. Optional Notes
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Consent Authorization Notes (Optional)',
                  hintText:
                      'e.g. Consent granted for ongoing cardiology consultation.',
                  prefixIcon: Icon(Icons.note_alt_outlined),
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton(
                onPressed: isLoading ? null : _submitGrant,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : const Text(
                        'Authorize & Grant Consent',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
