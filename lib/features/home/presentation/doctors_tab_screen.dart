import 'package:flutter/material.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';

/// Doctors placeholder tab.
class DoctorsTabScreen extends StatelessWidget {
  const DoctorsTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabDoctors),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.medical_services_outlined,
                size: 64,
                color: Color(0xFF006A71),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.tabDoctors,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.placeholderScreenContent,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
