import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/features/phr/application/contacts_controller.dart';
import 'package:healthdastaan/features/phr/data/models/patient_contact_model.dart';

/// Emergency Contacts (ICE) management screen for /v1/phr/me/contacts (UC-12).
class EmergencyContactsScreen extends ConsumerWidget {
  const EmergencyContactsScreen({super.key});

  static final _phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');

  Future<void> _showContactDialog(
    BuildContext context,
    WidgetRef ref, {
    PatientContactModel? existing,
  }) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final relCtrl = TextEditingController(text: existing?.relationship ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          existing == null ? 'Add Emergency Contact' : 'Edit Emergency Contact',
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (v) => (v == null || v.trim().length < 2)
                    ? 'Enter contact name'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: relCtrl,
                decoration: const InputDecoration(
                  labelText: 'Relationship (e.g. spouse, parent)',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Enter relationship'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(
                  labelText: 'Phone (+923001234567)',
                ),
                validator: (v) {
                  final raw = v?.trim() ?? '';
                  if (!_phoneRegex.hasMatch(raw)) {
                    return 'Enter 7 to 15 digits (optional leading +)';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) {
      try {
        if (existing == null) {
          await ref
              .read(contactsControllerProvider.notifier)
              .addContact(
                name: nameCtrl.text,
                relationship: relCtrl.text,
                phone: phoneCtrl.text,
              );
        } else {
          await ref
              .read(contactsControllerProvider.notifier)
              .updateContact(
                id: existing.id,
                name: nameCtrl.text,
                relationship: relCtrl.text,
                phone: phoneCtrl.text,
              );
        }
      } on Object catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localizedError(context, e))),
          );
        }
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    PatientContactModel contact,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Emergency Contact'),
        content: Text('Remove ${contact.name} from your emergency contacts?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(contactsControllerProvider.notifier)
          .deleteContact(contact.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Contacts (ICE)')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showContactDialog(context, ref),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Contact'),
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(contactsControllerProvider.notifier).refresh(),
        child: contactsAsync.when(
          loading: () => const ClinicalListShimmer(),
          error: (err, _) => ListView(
            padding: const EdgeInsets.all(20),
            children: [
              AppErrorState(
                errorMessage: localizedError(context, err),
                onRetry: () =>
                    ref.read(contactsControllerProvider.notifier).refresh(),
              ),
            ],
          ),
          data: (contacts) {
            if (contacts.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: const [
                  AppEmptyState(
                    title: 'No Emergency Contacts',
                    description:
                        'Add a trusted family member or emergency contact for your ICE & FHIR profile.',
                    icon: Icons.contact_emergency_outlined,
                  ),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: contacts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (ctx, idx) {
                final c = contacts[idx];
                return AppCard(
                  child: Row(
                    children: [
                      const Icon(Icons.contact_phone_rounded, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.name,
                              style: Theme.of(ctx).textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              '${c.relationship} • ${c.phone}',
                              style: Theme.of(ctx).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: 'Edit contact',
                        onPressed: () =>
                            _showContactDialog(context, ref, existing: c),
                      ),
                      IconButton(
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        icon: Icon(
                          Icons.delete_outline,
                          color: Theme.of(ctx).colorScheme.error,
                        ),
                        tooltip: 'Remove contact',
                        onPressed: () => _confirmDelete(context, ref, c),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
