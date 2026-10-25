import 'package:flutter/material.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';

/// Mental Health placeholder tab.
class MentalHealthTabScreen extends StatelessWidget {
  const MentalHealthTabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabMentalHealth),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.psychology_outlined,
                size: 64,
                color: Color(0xFF006A71),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.tabMentalHealth,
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
