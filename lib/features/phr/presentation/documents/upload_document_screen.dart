import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/app_form_components.dart';
import 'package:healthdastaan/core/widgets/clinical_file_picker.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/phr/application/documents_controller.dart';

/// Screen for selecting and uploading medical documents (PDF/JPEG/PNG) to Cloudflare R2 / backend storage.
class UploadDocumentScreen extends ConsumerStatefulWidget {
  const UploadDocumentScreen({super.key});

  @override
  ConsumerState<UploadDocumentScreen> createState() =>
      _UploadDocumentScreenState();
}

class _UploadDocumentScreenState extends ConsumerState<UploadDocumentScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedDocType = 'lab_report';
  final _descriptionController = TextEditingController();
  ClinicalFile? _file;

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleUpload() async {
    setState(() => _errorMessage = null);
    if (!_formKey.currentState!.validate()) return;

    final file = _file;
    if (file == null) {
      setState(() => _errorMessage = context.l10n.invalidClinicalFile);
      return;
    }
    setState(() => _isLoading = true);

    try {
      await ref
          .read(documentsControllerProvider.notifier)
          .uploadDocument(
            bytes: file.bytes,
            fileName: file.name,
            docType: _selectedDocType,
            description: _descriptionController.text.trim().isNotEmpty
                ? _descriptionController.text.trim()
                : null,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF00875A),
            behavior: SnackBarBehavior.floating,
            content: Text(
              'Document uploaded successfully to Cloudflare R2 storage!',
            ),
          ),
        );
        context.pop();
      }
    } on AppException catch (e) {
      if (mounted) setState(() => _errorMessage = localizedError(context, e));
    } on Object catch (e) {
      if (mounted) setState(() => _errorMessage = localizedError(context, e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _pickFile() async {
    setState(() => _isLoading = true);
    try {
      final file = await ClinicalFile.pick();
      if (mounted && file != null) {
        setState(() {
          _file = file;
          _errorMessage = null;
        });
      }
    } on Object {
      if (mounted) {
        setState(() => _errorMessage = context.l10n.invalidClinicalFile);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Medical Report'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                telemetryState: ClinicalTelemetryState.monitoring,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.cloud_upload_outlined,
                          color: vitality.brandCyan,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Clinical File Upload',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Max file size: 5MB. Supported formats: PDF (%PDF), JPEG, PNG. Binary magic bytes and SHA-256 integrity checks enforced.',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (_errorMessage != null) ...[
                AppErrorState(
                  errorMessage: _errorMessage!,
                  onRetry: () => setState(() => _errorMessage = null),
                ),
                const SizedBox(height: 16),
              ],

              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Document Information',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      initialValue: _selectedDocType,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Document Type *',
                        prefixIcon: Icon(Icons.folder_open_rounded),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'lab_report',
                          child: Text('Lab Report'),
                        ),
                        DropdownMenuItem(
                          value: 'prescription',
                          child: Text('Prescription / Order'),
                        ),
                        DropdownMenuItem(
                          value: 'imaging_report',
                          child: Text('Imaging / Radiology'),
                        ),
                        DropdownMenuItem(
                          value: 'discharge_summary',
                          child: Text('Discharge Summary'),
                        ),
                        DropdownMenuItem(
                          value: 'referral_letter',
                          child: Text('Referral Letter'),
                        ),
                        DropdownMenuItem(
                          value: 'clinical_note',
                          child: Text('Clinical Note'),
                        ),
                        DropdownMenuItem(
                          value: 'vaccination_card',
                          child: Text('Vaccination Record'),
                        ),
                        DropdownMenuItem(
                          value: 'other',
                          child: Text('Other Clinical Record'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedDocType = val);
                      },
                    ),
                    const SizedBox(height: 14),

                    AppFileUpload(
                      label: context.l10n.chooseClinicalFile,
                      name: _file?.name,
                      progress: _isLoading ? -1 : null,
                      onPick: _isLoading ? null : _pickFile,
                      onRemove: _isLoading || _file == null
                          ? null
                          : () => setState(() => _file = null),
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Description / Notes (Optional)',
                        hintText:
                            'e.g. Complete Blood Count (CBC) from Diagnostic Lab',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AppPrimaryButton(
                onPressed: _isLoading ? null : _handleUpload,
                isLoading: _isLoading,
                label: 'Upload Document to Cloud Storage',
                icon: Icons.cloud_upload_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
