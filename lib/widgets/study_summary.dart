import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class StudySummary extends StatelessWidget {
  final int knownCount;
  final int totalCount;
  final double score;
  final VoidCallback onStudyAgain;
  final VoidCallback onBackToDecks;

  const StudySummary(
      {super.key,
      required this.knownCount,
      required this.totalCount,
      required this.score,
      required this.onStudyAgain,
      required this.onBackToDecks});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        const Icon(Icons.task_alt, size: 54, color: AppColors.success),
        const SizedBox(height: 20),
        Text('Round complete',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        Text('Every round helps you see what to revisit.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 28),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border)),
          child: Column(children: [
            Text('${score.round()}%',
                style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary)),
            const Text('of cards marked known', textAlign: TextAlign.center),
            const SizedBox(height: 24),
            Wrap(
                alignment: WrapAlignment.center,
                spacing: 24,
                runSpacing: 12,
                children: [
                  Text('$knownCount known',
                      style: const TextStyle(
                          color: AppColors.success,
                          fontWeight: FontWeight.w600)),
                  Text('${totalCount - knownCount} to repeat',
                      style: const TextStyle(
                          color: AppColors.repeat,
                          fontWeight: FontWeight.w600)),
                ]),
          ]),
        ),
        const SizedBox(height: 28),
        FilledButton(onPressed: onStudyAgain, child: const Text('Study again')),
        const SizedBox(height: 12),
        OutlinedButton(
            onPressed: onBackToDecks, child: const Text('Back to decks')),
      ],
    );
  }
}
