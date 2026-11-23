import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:healthdastaan/app/theme/app_theme.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';
import 'package:healthdastaan/core/widgets/app_design_system_components.dart';
import 'package:healthdastaan/core/widgets/clinical_shimmer_loaders.dart';
import 'package:healthdastaan/core/widgets/clinical_vitality_components.dart';
import 'package:healthdastaan/features/home/presentation/home_shell_screen.dart';

/// Doctor Discovery and Appointment Governance Screen.
/// Features clean search, specialty filter chips, focused clinician cards,
/// and streamlined appointment booking bottom sheets.
class DoctorsTabScreen extends StatefulWidget {
  const DoctorsTabScreen({super.key});

  @override
  State<DoctorsTabScreen> createState() => _DoctorsTabScreenState();
}

class _DoctorsTabScreenState extends State<DoctorsTabScreen> {
  final _searchController = TextEditingController();
  String? _selectedSpecialty;

  // Verified Clinicians Inventory
  static const List<Map<String, String>> _clinicians = [
    {
      'id': '550e8400-e29b-41d4-a716-446655440000',
      'name': 'Dr. Zahid Hussain',
      'specialty': 'Cardiology',
      'license': 'PMDC-12345',
      'facility': 'HealthDastaan General Hospital',
      'availability': 'Available Today',
      'initials': 'ZH',
    },
    {
      'id': '612e8400-e29b-41d4-a716-446655441111',
      'name': 'Dr. Fatima Rehman',
      'specialty': 'Psychiatry',
      'license': 'PMDC-67890',
      'facility': 'Mind & Wellness Institute',
      'availability': 'Available Tomorrow',
      'initials': 'FR',
    },
    {
      'id': '723e8400-e29b-41d4-a716-446655442222',
      'name': 'Dr. Ali Hassan',
      'specialty': 'General Medicine',
      'license': 'PMDC-54321',
      'facility': 'City Clinical Care Center',
      'availability': 'Available Today',
      'initials': 'AH',
    },
    {
      'id': '834e8400-e29b-41d4-a716-446655443333',
      'name': 'Dr. Sara Ahmed',
      'specialty': 'Neurology',
      'license': 'PMDC-98765',
      'facility': 'Neuro & Spine Clinic',
      'availability': 'Available Wed, 10 AM',
      'initials': 'SA',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, String>> get _filteredClinicians {
    final query = _searchController.text.trim().toLowerCase();
    return _clinicians.where((doc) {
      final matchesSearch = query.isEmpty ||
          doc['name']!.toLowerCase().contains(query) ||
          doc['specialty']!.toLowerCase().contains(query) ||
          doc['facility']!.toLowerCase().contains(query);

      final matchesSpecialty = _selectedSpecialty == null ||
          doc['specialty']!.toLowerCase() == _selectedSpecialty!.toLowerCase();

      return matchesSearch && matchesSpecialty;
    }).toList();
  }

  void _showBookingBottomSheet(BuildContext context, Map<String, String> doctor) {
    var selectedSlot = 'Morning (10:00 AM)';
    var consultationType = 'In-Person Clinic';
    final reasonController = TextEditingController();

    unawaited(
      AppBottomSheet.show<void>(
        context: context,
        child: StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Book Consultation',
                      style: Theme.of(modalCtx).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(modalCtx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Doctor Info Summary
                Row(
                  children: [
                    ClinicalAvatarImage(initials: doctor['initials']!, size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(doctor['name']!, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                          Text('${doctor['specialty']} • ${doctor['license']}'),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Consultation Mode
                Text('Consultation Mode', style: Theme.of(modalCtx).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('In-Person Clinic')),
                        selected: consultationType == 'In-Person Clinic',
                        onSelected: (s) {
                          if (s) setModalState(() => consultationType = 'In-Person Clinic');
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Teleconsult Video')),
                        selected: consultationType == 'Teleconsult Video',
                        onSelected: (s) {
                          if (s) setModalState(() => consultationType = 'Teleconsult Video');
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Slot Selection
                Text('Select Available Slot', style: Theme.of(modalCtx).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: selectedSlot,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.access_time_rounded),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Morning (10:00 AM)', child: Text('Morning Slot (10:00 AM)')),
                    DropdownMenuItem(value: 'Afternoon (02:30 PM)', child: Text('Afternoon Slot (02:30 PM)')),
                    DropdownMenuItem(value: 'Evening (06:00 PM)', child: Text('Evening Slot (06:00 PM)')),
                  ],
                  onChanged: (val) {
                    if (val != null) setModalState(() => selectedSlot = val);
                  },
                ),
                const SizedBox(height: 16),

                // Consultation Reason
                TextFormField(
                  controller: reasonController,
                  decoration: const InputDecoration(
                    labelText: 'Reason for Consultation (Optional)',
                    hintText: 'e.g. Regular cardiac checkup & blood pressure review',
                  ),
                ),
                const SizedBox(height: 24),

                // Confirm Action Button
                AppPrimaryButton(
                  onPressed: () {
                    Navigator.of(modalCtx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        backgroundColor: const Color(0xFF00875A),
                        behavior: SnackBarBehavior.floating,
                        content: Text('Appointment requested with ${doctor['name']} for $selectedSlot.'),
                      ),
                    );
                  },
                  label: 'Confirm Appointment Request',
                  icon: Icons.calendar_month_rounded,
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vitality = context.vitality;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final doctors = _filteredClinicians;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Open Menu',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => HomeShellScreen.scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(l10n.tabDoctors),
      ),
      body: Column(
        children: [
          // Search & Filter Header Container
          Container(
            padding: const EdgeInsets.all(16),
            color: colorScheme.surfaceContainerLow,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search doctor by name, specialty, or hospital...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                  ),
                  onChanged: (val) {
                    setState(() {});
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All Specialty'),
                        selected: _selectedSpecialty == null,
                        onSelected: (_) => setState(() => _selectedSpecialty = null),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Cardiology'),
                        selected: _selectedSpecialty == 'Cardiology',
                        onSelected: (_) => setState(() => _selectedSpecialty = 'Cardiology'),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Psychiatry'),
                        selected: _selectedSpecialty == 'Psychiatry',
                        onSelected: (_) => setState(() => _selectedSpecialty = 'Psychiatry'),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('General Medicine'),
                        selected: _selectedSpecialty == 'General Medicine',
                        onSelected: (_) => setState(() => _selectedSpecialty = 'General Medicine'),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Neurology'),
                        selected: _selectedSpecialty == 'Neurology',
                        onSelected: (_) => setState(() => _selectedSpecialty = 'Neurology'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Clinicians List Content Area
          Expanded(
            child: doctors.isEmpty
                ? AppEmptyState(
                    title: 'No Clinicians Found',
                    description: 'No verified doctors match your search or specialty filter.',
                    icon: Icons.person_search_rounded,
                    actionLabel: 'Reset Filters',
                    onActionPressed: () {
                      setState(() {
                        _searchController.clear();
                        _selectedSpecialty = null;
                      });
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: doctors.length,
                    separatorBuilder: (ctx, i) => const SizedBox(height: 14),
                    itemBuilder: (ctx, index) {
                      final doc = doctors[index];
                      return AppCard(
                        telemetryState: ClinicalTelemetryState.cleared,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClinicalAvatarImage(
                                  initials: doc['initials']!,
                                  size: 52,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        doc['name']!,
                                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${doc['specialty']} • ${doc['license']}',
                                        style: textTheme.bodySmall?.copyWith(color: vitality.brandPrimary, fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        doc['facility']!,
                                        style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
                                      ),
                                    ],
                                  ),
                                ),
                                AppStatusBadge(
                                  label: doc['availability']!,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: AppSecondaryButton(
                                    onPressed: () => unawaited(context.push('/consent/grant')),
                                    label: 'Share Records',
                                    icon: Icons.shield_outlined,
                                    height: 42,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: AppPrimaryButton(
                                    onPressed: () => _showBookingBottomSheet(context, doc),
                                    label: 'Book Visit',
                                    icon: Icons.calendar_month_rounded,
                                    height: 42,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
