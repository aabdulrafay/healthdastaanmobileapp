import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/error/app_exception.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/phr/application/documents_controller.dart';

/// Screen for selecting and uploading medical documents (PDF/JPEG/PNG) to Cloudflare R2 / backend storage.
class UploadDocumentScreen extends ConsumerStatefulWidget {
  const UploadDocumentScreen({super.key});

  @override
  ConsumerState<UploadDocumentScreen> createState() => _UploadDocumentScreenState();
}

class _UploadDocumentScreenState extends ConsumerState<UploadDocumentScreen> {
  final _formKey = GlobalKey<FormState>();

  String _selectedDocType = 'lab_report';
  final _descriptionController = TextEditingController();
  final _fileNameController = TextEditingController(text: 'cbc_report.pdf');

  // Demo binary payload for PDF/Document upload validation (e.g. valid %PDF header)
  final Uint8List _fileBytes = Uint8List.fromList([
    0x25, 0x50, 0x44, 0x46, 0x2D, 0x31, 0x2E, 0x35, // %PDF-1.5
    0x0A, 0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A,
    ...List.generate(128, (i) => i % 256),
  ]);

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _descriptionController.dispose();
    _fileNameController.dispose();
    super.dispose();
  }

  Future<void> _handleUpload() async {
    setState(() => _errorMessage = null);
    if (!_formKey.currentState!.validate()) return;

    final fileName = _fileNameController.text.trim();
    if (fileName.toLowerCase().endsWith('.svg')) {
      setState(() => _errorMessage = 'SVG files are prohibited for security policy adherence.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(documentsControllerProvider.notifier).uploadDocument(
            bytes: _fileBytes,
            fileName: fileName,
            docType: _selectedDocType,
            description: _descriptionController.text.trim().isNotEmpty
                ? _descriptionController.text.trim()
                : null,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFF00875A),
            content: Text('Document uploaded successfully to Cloudflare R2 storage!'),
          ),
        );
        context.pop();
      }
    } on AppException catch (e) {
      if (mounted) setState(() => _errorMessage = e.message);
    } on Object catch (e) {
      if (mounted) setState(() => _errorMessage = e.toString());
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
              ClinicalCard(
                telemetryState: ClinicalTelemetryState.monitoring,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.cloud_upload_outlined, color: vitality.brandCyan, size: 28),
                        const SizedBox(width: 12),
                        Text('Clinical File Upload', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Max file size: 5MB. Supported formats: PDF (%PDF), JPEG, PNG. Binary magic bytes and SHA-256 integrity checks enforced.',
                      style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.errorContainer.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(_errorMessage!, style: textTheme.bodySmall?.copyWith(color: colorScheme.onErrorContainer)),
                ),
                const SizedBox(height: 16),
              ],

              ClinicalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Document Information', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      initialValue: _selectedDocType,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Document Type *',
                        prefixIcon: Icon(Icons.folder_open_rounded),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'lab_report', child: Text('Lab Report')),
                        DropdownMenuItem(value: 'prescription', child: Text('Prescription / Order')),
                        DropdownMenuItem(value: 'imaging_report', child: Text('Imaging / Radiology')),
                        DropdownMenuItem(value: 'discharge_summary', child: Text('Discharge Summary')),
                        DropdownMenuItem(value: 'referral_letter', child: Text('Referral Letter')),
                        DropdownMenuItem(value: 'clinical_note', child: Text('Clinical Note')),
                        DropdownMenuItem(value: 'vaccination_card', child: Text('Vaccination Record')),
                        DropdownMenuItem(value: 'other', child: Text('Other Clinical Record')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedDocType = val);
                      },
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _fileNameController,
                      decoration: const InputDecoration(
                        labelText: 'File Name *',
                        hintText: 'e.g. blood_test_nov2026.pdf',
                        prefixIcon: Icon(Icons.description_outlined),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'File name is required';
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Description / Notes',
                        hintText: 'e.g. Complete Blood Count (CBC) from Diagnostic Lab',
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _handleUpload,
                icon: const Icon(Icons.cloud_upload_rounded),
                label: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Upload Document to Cloud Storage'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
