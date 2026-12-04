import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/card_deck.dart';
import '../providers/deck_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_page.dart';
import '../widgets/deck_card.dart';
import 'generator_screen.dart';
import 'study_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openGenerator(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const GeneratorScreen()));
  }

  Future<void> _confirmDelete(BuildContext context, CardDeck deck) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete deck?'),
        content: Text(
            'Remove “${deck.title}” and its ${deck.cards.length} cards from this device?'),
        actions: [
          TextButton(
              autofocus: true,
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete deck'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<DeckProvider>().deleteDeck(deck.id);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not delete the deck. Try again.')));
      }
      return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Deck deleted')));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DeckProvider>();
    final deckCount = provider.decks.length;
    final cardCount = provider.totalCards;
    return Scaffold(
      appBar: AppBar(title: const Text('StudySnap')),
      floatingActionButton: !provider.ready
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openGenerator(context),
              icon: const Icon(Icons.add),
              label: const Text('New deck'),
            ),
      body: AppPage(children: [
        if (provider.loading) const LinearProgressIndicator(),
        if (provider.loadError != null) ...[
          Text(provider.loadError!),
          TextButton(onPressed: provider.load, child: const Text('Retry')),
        ],
        if (provider.ready) ...[
          Text('My decks', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(
              '$deckCount ${deckCount == 1 ? 'deck' : 'decks'} · '
              '$cardCount ${cardCount == 1 ? 'card' : 'cards'} to explore'),
          const SizedBox(height: 24),
          if (provider.decks.isEmpty)
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16)),
              child: Column(children: [
                const Icon(Icons.style_outlined,
                    size: 44, color: AppColors.primary),
                const SizedBox(height: 18),
                Text('Your first deck starts here',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                const Text('Create flashcards from a topic, notes or a photo.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 20),
                FilledButton(
                    onPressed: () => _openGenerator(context),
                    child: const Text('Create a deck')),
              ]),
            )
          else
            for (final (index, deck) in provider.decks.indexed)
              DeckCard(
                deck: deck,
                accent:
                    AppColors.deckAccents[index % AppColors.deckAccents.length],
                onOpen: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => StudyScreen(deck: deck))),
                onDelete: () => _confirmDelete(context, deck),
              ),
        ],
      ]),
    );
  }
}
