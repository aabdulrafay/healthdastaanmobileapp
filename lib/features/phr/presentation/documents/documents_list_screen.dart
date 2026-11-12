import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/phr/application/documents_controller.dart';
import 'package:intl/intl.dart';

/// Screen displaying list of uploaded clinical document references (lab reports, discharge summaries, etc.).
class DocumentsListScreen extends ConsumerWidget {
  const DocumentsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documentsAsync = ref.watch(documentsControllerProvider);
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Medical Documents & Reports'),
        actions: [
          IconButton(
            tooltip: 'Upload Document',
            icon: const Icon(Icons.cloud_upload_outlined),
            onPressed: () => context.push('/phr/documents/upload'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(documentsControllerProvider.notifier).refresh(),
        child: documentsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              ClinicalCard(
                telemetryState: ClinicalTelemetryState.attention,
                child: Column(
                  children: [
                    Icon(Icons.error_outline_rounded, color: colorScheme.error, size: 40),
                    const SizedBox(height: 10),
                    Text('Failed to load documents', style: textTheme.titleSmall),
                    const SizedBox(height: 6),
                    Text(err.toString(), style: textTheme.bodySmall, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.read(documentsControllerProvider.notifier).refresh(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          data: (paginated) {
            if (paginated.items.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(32),
                children: [
                  Center(
                    child: Column(
                      children: [
                        Icon(Icons.folder_open_rounded, size: 64, color: colorScheme.outline),
                        const SizedBox(height: 16),
                        Text('No Documents Uploaded', style: textTheme.titleMedium),
                        const SizedBox(height: 6),
                        Text('Upload lab reports, prescriptions, or discharge summaries using the button below.', style: textTheme.bodySmall, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ],
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: paginated.items.length,
              separatorBuilder: (ctx, i) => const SizedBox(height: 12),
              itemBuilder: (ctx, index) {
                final doc = paginated.items[index];
                final dateFormatted = doc.uploadedAt != null
                    ? DateFormat('dd MMM yyyy, HH:mm').format(DateTime.parse(doc.uploadedAt!))
                    : 'Uploaded recently';

                return ClinicalCard(
                  telemetryState: ClinicalTelemetryState.cleared,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          doc.isPdf ? Icons.picture_as_pdf_rounded : Icons.insert_drive_file_rounded,
                          color: vitality.brandCyan,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(doc.fileName, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text('${doc.docTypeDisplay} • ${doc.formattedSize}', style: textTheme.bodySmall?.copyWith(color: colorScheme.outline)),
                            Text(dateFormatted, style: textTheme.labelSmall?.copyWith(color: colorScheme.outline)),
                          ],
                        ),
                      ),
                      ClinicalStatusChip(
                        label: doc.status.toUpperCase(),
                        type: ClinicalChipType.normal,
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/phr/documents/upload'),
        icon: const Icon(Icons.cloud_upload_rounded),
        label: const Text('Upload Report'),
      ),
    );
  }
}
