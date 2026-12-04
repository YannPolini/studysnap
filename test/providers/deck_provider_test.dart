import 'package:flutter_test/flutter_test.dart';
import '../sample_decks.dart';
import 'package:starter_flutter/providers/deck_provider.dart';
import 'package:starter_flutter/models/card_deck.dart';
import '../test_services.dart';

class FailingStorage extends MemoryStorage {
  FailingStorage() : super(SampleDecks.create());
  @override
  Future<void> save(CardDeck deck) async => throw StateError('disk full');
  @override
  Future<void> delete(String id) async => throw StateError('disk full');
}

void main() {
  test('Generated deck is persisted before it appears on Home', () async {
    final storage = MemoryStorage([]);
    final provider = DeckProvider(storage: storage, ai: TestAi());
    await provider.load();
    expect(await provider.generate(title: 'Notes', text: 'widgets'), isTrue);
    expect(provider.decks.single, same(storage.saved.single));
    expect(provider.totalCards, 5);
    expect(() => provider.decks.clear(), throwsUnsupportedError);
  });

  test('Failed writes preserve the last committed state', () async {
    final provider = DeckProvider(storage: FailingStorage(), ai: TestAi());
    await provider.load();
    final before = provider.decks.first;
    expect(await provider.generate(title: 'New', text: 'topic'), isFalse);
    expect(provider.decks.length, 3);
    await expectLater(
        provider.recordStudyScore(before.id, 80), throwsStateError);
    await expectLater(provider.deleteDeck(before.id), throwsStateError);
    expect(provider.decks.first, same(before));
  });
}
