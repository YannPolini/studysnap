import 'package:material_ui/material_ui.dart';

import '../models/flashcard.dart';
import '../theme/app_theme.dart';

class FlashcardView extends StatelessWidget {
  final Flashcard card;
  final bool answerVisible;
  final VoidCallback onReveal;

  const FlashcardView(
      {super.key,
      required this.card,
      required this.answerVisible,
      required this.onReveal});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: !answerVisible,
      label: answerVisible ? 'Answer' : 'Flashcard. Tap to reveal answer.',
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.border)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: answerVisible ? null : onReveal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 300),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                      answerVisible
                          ? Icons.lightbulb_outline
                          : Icons.help_outline,
                      color: AppColors.primary,
                      size: 28),
                  const SizedBox(height: 16),
                  Text(answerVisible ? 'Answer' : 'Question',
                      style: const TextStyle(
                          color: AppColors.muted, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 24),
                  Text(answerVisible ? card.answer : card.question,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(height: 1.45)),
                  if (!answerVisible) ...[
                    const SizedBox(height: 28),
                    const Text('Tap the card to reveal',
                        style: TextStyle(color: AppColors.muted, fontSize: 13)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
