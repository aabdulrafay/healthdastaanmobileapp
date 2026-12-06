import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/design_tokens.dart';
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
          tooltip: context.l10n.openNavigationMenu,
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
              label: Text(context.l10n.mobileSharedPatients),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DesignTokens.space16,
              DesignTokens.space12,
              DesignTokens.space16,
              DesignTokens.space8,
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText:
                    context.l10n.mobileSearchVerifiedDoctorsByNameOrSpecialty,
                prefixIcon: const Icon(Icons.search_rounded),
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
                  padding: const EdgeInsets.all(DesignTokens.space20),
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
                      padding: const EdgeInsets.all(DesignTokens.space20),
                      children: [
                        AppEmptyState(
                          title: context.l10n.mobileNoVerifiedDoctorsFound,
                          description: context
                              .l10n
                              .mobileApprovedPractitionersWillAppearHereOnceVerified,
                          icon: Icons.medical_services_outlined,
                          actionLabel: q.isEmpty
                              ? null
                              : context.l10n.recordClearSearch,
                          onActionPressed: q.isEmpty
                              ? null
                              : () => setState(_searchController.clear),
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(DesignTokens.space16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: DesignTokens.space12),
                    itemBuilder: (ctx, idx) {
                      final doc = filtered[idx];
                      return AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.verified_user_rounded,
                                  color: DesignTokens.paletteOf(
                                    context,
                                  )['success'],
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
                                        '${doc.category} • ${doc.registrationNumber ?? context.l10n.statusClinicHospitalStatusVerified}',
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
                              const SizedBox(height: DesignTokens.space8),
                              Text(
                                doc.bio!,
                                style: Theme.of(ctx).textTheme.bodySmall,
                              ),
                            ],
                            const SizedBox(height: DesignTokens.space12),
                            SizedBox(
                              height: 48,
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => context.push('/consent/grant'),
                                icon: const Icon(Icons.shield_outlined),
                                label: Text(context.l10n.mobileGrantConsent),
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
