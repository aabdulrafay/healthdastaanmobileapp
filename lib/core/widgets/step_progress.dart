import 'package:flutter/material.dart';
import 'package:healthdastaan/core/l10n/l10n.dart';

class StepProgress extends StatelessWidget {
  const StepProgress(this.index, this.titles, {super.key});
  final int index;
  final List<String> titles;
  @override
  Widget build(BuildContext context) {
    final label = context.l10n.uxStep(index + 1, titles.length);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(liveRegion: true, child: Text(label)),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: (index + 1) / titles.length),
          const SizedBox(height: 12),
          Text(titles[index], style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}
