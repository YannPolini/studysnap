import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:starter_flutter/models/card_deck.dart';
import 'package:starter_flutter/models/flashcard.dart';

void main() {
  test('Deck survives JSON text storage with its cards and latest score', () {
    final original = CardDeck(
      id: 'deck-1',
      title: 'Flutter basics',
      createdAt: DateTime.utc(2026, 11, 28, 12, 30),
      cards: [
        Flashcard(question: 'Which language does Flutter use?', answer: 'Dart'),
        Flashcard(question: 'What describes a Flutter UI?', answer: 'Widgets'),
      ],
      lastStudyScore: 75.5,
    );

    final savedText = jsonEncode(original.toJson());
    final restored = CardDeck.fromJson(
      jsonDecode(savedText) as Map<String, dynamic>,
    );

    expect(restored.id, original.id);
    expect(restored.title, original.title);
    expect(restored.createdAt, original.createdAt);
    expect(restored.cards.map((card) => card.toJson()).toList(), [
      {'question': 'Which language does Flutter use?', 'answer': 'Dart'},
      {'question': 'What describes a Flutter UI?', 'answer': 'Widgets'},
    ]);
    expect(restored.lastStudyScore, 75.5);
  });

  test('An unstudied deck keeps its score unset after JSON storage', () {
    final original = CardDeck(
      id: 'deck-new',
      title: 'New deck',
      createdAt: DateTime.utc(2026, 11, 28),
      cards: [],
    );

    final restored = CardDeck.fromJson(
      jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
    );

    expect(restored.lastStudyScore, isNull);
    expect(restored.cards, isEmpty);
  });

  test('A whole-number JSON score can be loaded as a double', () {
    final savedJson = jsonDecode('''
      {
        "id": "deck-1",
        "title": "Flutter basics",
        "createdAt": "2026-11-28T12:30:00.000Z",
        "cards": [],
        "lastStudyScore": 75
      }
    ''') as Map<String, dynamic>;

    final deck = CardDeck.fromJson(savedJson);

    expect(deck.lastStudyScore, isA<double>());
    expect(deck.lastStudyScore, 75.0);
  });
}
