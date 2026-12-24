import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_drawer.dart';
import 'package:healthdastaan/features/appointments/presentation/doctor_appointments_screen.dart';
import 'package:healthdastaan/features/auth/application/auth_controller.dart';
import 'package:healthdastaan/features/consent/presentation/shared_patients_screen.dart';
import 'package:healthdastaan/features/doctor/presentation/doctor_home_tab.dart';
import 'package:healthdastaan/features/doctor/presentation/doctor_profile_tab.dart';
import 'package:healthdastaan/features/doctor/presentation/doctor_requests_tab.dart';

/// Stateful shell providing persistent bottom navigation and HCI side drawer
/// separated cleanly by active mode (Patient mode vs Doctor mode, G2 & G5).
class HomeShellScreen extends ConsumerStatefulWidget {
  const HomeShellScreen({
    required this.navigationShell,
    super.key,
  });

  static final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>(
    debugLabel: 'homeShellScaffold',
  );

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends ConsumerState<HomeShellScreen> {
  int _doctorTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final activeMode = ref.watch(activeModeProvider);

    if (activeMode == 'practitioner') {
      return PopScope(
        canPop: _doctorTabIndex == 0,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && _doctorTabIndex != 0) {
            setState(() => _doctorTabIndex = 0);
          }
        },
        child: Scaffold(
          key: HomeShellScreen.scaffoldKey,
          drawer: AppDrawer(
            onDoctorProfile: () => setState(() => _doctorTabIndex = 4),
          ),
          body: DoctorHomeTab(
            selectedIndex: _doctorTabIndex,
            onSelectTab: (idx) => setState(() => _doctorTabIndex = idx),
            otherTabs: const [
              DoctorRequestsTab(),
              DoctorAppointmentsScreen(),
              SharedPatientsScreen(),
              DoctorProfileTab(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            labelTextStyle: WidgetStatePropertyAll(
              Theme.of(context).textTheme.labelSmall,
            ),
            selectedIndex: _doctorTabIndex,
            onDestinationSelected: (index) {
              setState(() => _doctorTabIndex = index);
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home_rounded),
                label: l10n.tabHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.inbox_outlined),
                selectedIcon: const Icon(Icons.inbox_rounded),
                label: l10n.uxRequests,
              ),
              NavigationDestination(
                icon: const Icon(Icons.event_note_outlined),
                selectedIcon: const Icon(Icons.event_note_rounded),
                label: l10n.uxVisits,
              ),
              NavigationDestination(
                icon: const Icon(Icons.people_outlined),
                selectedIcon: const Icon(Icons.people_rounded),
                label: l10n.uxPatients,
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline),
                selectedIcon: const Icon(Icons.person_rounded),
                label: l10n.tabProfile,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      key: HomeShellScreen.scaffoldKey,
      drawer: const AppDrawer(),
      body: widget.navigationShell,
      bottomNavigationBar: NavigationBar(
        labelTextStyle: WidgetStatePropertyAll(
          Theme.of(context).textTheme.labelSmall,
        ),
        selectedIndex: widget.navigationShell.currentIndex,
        onDestinationSelected: (index) {
          widget.navigationShell.goBranch(
            index,
            initialLocation: index == widget.navigationShell.currentIndex,
          );
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.tabHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.description_outlined),
            selectedIcon: const Icon(Icons.description_rounded),
            label: l10n.uxRecords,
          ),
          NavigationDestination(
            icon: const Icon(Icons.psychology_outlined),
            selectedIcon: const Icon(Icons.psychology_rounded),
            label: l10n.uxWellness,
          ),
          NavigationDestination(
            icon: const Icon(Icons.medical_services_outlined),
            selectedIcon: const Icon(Icons.medical_services_rounded),
            label: l10n.tabDoctors,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.tabProfile,
          ),
        ],
      ),
    );
  }
}
