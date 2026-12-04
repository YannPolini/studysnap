import 'package:material_ui/material_ui.dart';

import '../models/card_deck.dart';
import '../theme/app_theme.dart';

class DeckCard extends StatelessWidget {
  final CardDeck deck;
  final Color accent;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const DeckCard(
      {super.key,
      required this.deck,
      required this.accent,
      required this.onOpen,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final date =
        MaterialLocalizations.of(context).formatShortDate(deck.createdAt);
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 8, 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 52,
                decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.style_outlined, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(deck.title,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    Text('${deck.cards.length} cards · $date',
                        style: Theme.of(context).textTheme.bodyMedium),
                    const SizedBox(height: 12),
                    Text(
                      deck.lastStudyScore == null
                          ? 'Ready for your first round'
                          : 'Last round: ${deck.lastStudyScore!.round()}% known',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: deck.lastStudyScore == null
                              ? AppColors.muted
                              : AppColors.success),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Options for ${deck.title}',
                onSelected: (value) {
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                      value: 'delete',
                      child: Row(children: [
                        Icon(Icons.delete_outline, color: AppColors.danger),
                        SizedBox(width: 10),
                        Text('Delete deck')
                      ])),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
