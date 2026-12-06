import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/core/l10n/error_message.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/auth/domain/auth_state.dart';
import 'package:healthdastaan/features/consent/application/shared_patients_controller.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';

/// Doctor Discovery & Practitioner Shared Patients Hub using live GET /v1/directory/practitioners.
class DoctorsTabScreen extends ConsumerStatefulWidget {
  const DoctorsTabScreen({super.key});

  @override
  ConsumerState<DoctorsTabScreen> createState() => _DoctorsTabScreenState();
}

class _DoctorsTabScreenState extends ConsumerState<DoctorsTabScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final authState = ref.watch(authControllerProvider);
    final isPractitioner =
        authState is Authenticated && authState.user.isPractitioner;
    final dirAsync = ref.watch(directoryPractitionersProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Open Menu',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () =>
              HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(l10n.tabDoctors),
        actions: [
          if (isPractitioner)
            TextButton.icon(
              onPressed: () => context.push('/shared/patients'),
              icon: const Icon(Icons.people_alt_outlined),
              label: const Text('Shared Patients'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search verified doctors by name or specialty...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async =>
                  ref.invalidate(directoryPractitionersProvider),
              child: dirAsync.when(
                loading: () => const ClinicalListShimmer(),
                error: (err, _) => ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    AppErrorState(
                      errorMessage: localizedError(context, err),
                      onRetry: () =>
                          ref.invalidate(directoryPractitionersProvider),
                    ),
                  ],
                ),
                data: (doctors) {
                  final q = _searchController.text.trim().toLowerCase();
                  final filtered = doctors.where((d) {
                    if (q.isEmpty) return true;
                    return d.fullName.toLowerCase().contains(q) ||
                        d.category.toLowerCase().contains(q);
                  }).toList();

                  if (filtered.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(20),
                      children: const [
                        AppEmptyState(
                          title: 'No Verified Doctors Found',
                          description:
                              'Approved practitioners will appear here once verified.',
                          icon: Icons.medical_services_outlined,
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (ctx, idx) {
                      final doc = filtered[idx];
                      return AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.verified_user_rounded,
                                  color: Color(0xFF00875A),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        doc.fullName,
                                        style: Theme.of(ctx)
                                            .textTheme
                                            .titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      Text(
                                        '${doc.category} • ${doc.registrationNumber ?? 'Verified'}',
                                        style: Theme.of(
                                          ctx,
                                        ).textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (doc.bio != null && doc.bio!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                doc.bio!,
                                style: Theme.of(ctx).textTheme.bodySmall,
                              ),
                            ],
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 48,
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => context.push('/consent/grant'),
                                icon: const Icon(Icons.shield_outlined),
                                label: const Text('Grant Consent'),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
