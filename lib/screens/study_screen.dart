import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/card_deck.dart';
import '../providers/deck_provider.dart';
import '../widgets/app_page.dart';
import '../widgets/flashcard_view.dart';
import '../widgets/study_summary.dart';

class StudyScreen extends StatefulWidget {
  final CardDeck deck;

  const StudyScreen({super.key, required this.deck});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  // These counts only belong to the current round.
  int _cardIndex = 0;
  int _knownCount = 0;
  bool _saving = false;
  bool _answerVisible = false;
  bool get _finished => _score != null;
  bool _allowLeave = false;
  bool _checkingLeave = false;
  double? _score;

  bool get _hasProgress => !_finished && (_cardIndex > 0 || _answerVisible);

  void _revealAnswer() {
    setState(() => _answerVisible = true);
  }

  double _calculateScore(int knownCount, int totalCount) {
    if (totalCount == 0) return 0;
    return knownCount / totalCount * 100;
  }

  Future<void> _recordAnswer(bool known) async {
    if (_saving || !_answerVisible || _finished) return;
    final knownCount = _knownCount + (known ? 1 : 0);
    final isLast = _cardIndex == widget.deck.cards.length - 1;
    final score =
        isLast ? _calculateScore(knownCount, widget.deck.cards.length) : null;
    if (score != null) {
      setState(() => _saving = true);
      try {
        await context
            .read<DeckProvider>()
            .recordStudyScore(widget.deck.id, score);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text(
                  'Could not save your score. Rate this card again to retry.')));
        }
        return;
      } finally {
        if (mounted) setState(() => _saving = false);
      }
      if (!mounted) return;
    }
    setState(() {
      _knownCount = knownCount;
      _answerVisible = false;
      if (isLast) {
        _score = score;
      } else {
        _cardIndex++;
      }
    });
  }

  void _studyAgain() {
    setState(() {
      _cardIndex = 0;
      _knownCount = 0;
      _answerVisible = false;
      _score = null;
    });
  }

  Future<void> _leave() async {
    if (_checkingLeave || _saving) return;
    _checkingLeave = true;
    var leave = !_hasProgress;
    if (!leave) {
      leave = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('Leave this round?'),
              content:
                  const Text('Progress in this unfinished round will be lost.'),
              actions: [
                TextButton(
                    autofocus: true,
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('Keep studying')),
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text('Leave round')),
              ],
            ),
          ) ??
          false;
    }
    if (!mounted) return;
    _checkingLeave = false;
    if (!leave) return;
    setState(() => _allowLeave = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final deck = widget.deck;
    return PopScope(
      canPop: _allowLeave || !_hasProgress,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
            title: const Text('Study'), leading: BackButton(onPressed: _leave)),
        body: AppPage(children: [
          if (deck.cards.isEmpty) ...[
            Text('No cards in this deck',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 12),
            const Text('Choose another deck to start a round.'),
            const SizedBox(height: 24),
            OutlinedButton(
                onPressed: _leave, child: const Text('Back to decks')),
          ] else if (_finished)
            StudySummary(
                knownCount: _knownCount,
                totalCount: deck.cards.length,
                score: _score!,
                onStudyAgain: _studyAgain,
                onBackToDecks: _leave)
          else ...[
            Text(deck.title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 10),
            Text('Card ${_cardIndex + 1} of ${deck.cards.length}'),
            const SizedBox(height: 12),
            Semantics(
                label: 'Study progress',
                child: LinearProgressIndicator(
                    value: (_cardIndex + 1) / deck.cards.length,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(4))),
            const SizedBox(height: 28),
            FlashcardView(
                card: deck.cards[_cardIndex],
                answerVisible: _answerVisible,
                onReveal: _revealAnswer),
            const SizedBox(height: 12),
            if (!_answerVisible)
              TextButton.icon(
                  onPressed: _revealAnswer,
                  icon: const Icon(Icons.touch_app_outlined),
                  label: const Text('Reveal answer')),
            const SizedBox(height: 20),
            Text(
                _answerVisible
                    ? 'How did you do?'
                    : 'Reveal the answer before rating this card.',
                textAlign: TextAlign.center),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(
                  child: OutlinedButton(
                      onPressed: _answerVisible && !_saving
                          ? () => _recordAnswer(false)
                          : null,
                      child:
                          const Text('Repeat', textAlign: TextAlign.center))),
              const SizedBox(width: 12),
              Expanded(
                  child: FilledButton(
                      onPressed: _answerVisible && !_saving
                          ? () => _recordAnswer(true)
                          : null,
                      child: const Text('Known', textAlign: TextAlign.center))),
            ]),
          ],
        ]),
      ),
    );
  }
}
