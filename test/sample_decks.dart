import 'package:starter_flutter/models/card_deck.dart';
import 'package:starter_flutter/models/flashcard.dart';

class SampleDecks {
  static List<Flashcard> flutterCards() => [
        Flashcard(
          question: 'What is a widget in Flutter?',
          answer: 'A description of part of the user interface.',
        ),
        Flashcard(
          question: 'What does setState() tell Flutter?',
          answer: 'That local state changed and the widget should rebuild.',
        ),
        Flashcard(
          question: 'What is the difference between a Row and a Column?',
          answer: 'A Row arranges children horizontally; a Column vertically.',
        ),
        Flashcard(
          question: 'What does a StatelessWidget describe?',
          answer: 'A widget with no separate mutable State object of its own.',
        ),
        Flashcard(
          question: 'What is hot reload useful for?',
          answer:
              'Seeing code changes quickly while usually preserving app state.',
        ),
      ];

  static List<CardDeck> create() => [
        CardDeck(
          id: 'sample-flutter',
          title: 'Flutter fundamentals',
          createdAt: DateTime(2026, 11, 28),
          cards: flutterCards(),
          lastStudyScore: 80,
        ),
        CardDeck(
          id: 'sample-dart',
          title: 'Getting to know Dart',
          createdAt: DateTime(2026, 11, 27),
          cards: [
            Flashcard(
                question: 'What does final mean?',
                answer: 'A variable can be assigned only once.'),
            Flashcard(
                question: 'What does String? allow?',
                answer: 'A string value or null.'),
            Flashcard(
                question: 'What is a named argument?',
                answer: 'An argument passed using its parameter name.'),
            Flashcard(
                question: 'What does required mean?',
                answer: 'The caller must supply the named argument.'),
            Flashcard(
                question: 'What is a factory constructor?',
                answer: 'A constructor that returns an instance explicitly.'),
          ],
        ),
        CardDeck(
          id: 'sample-data',
          title: 'APIs & local data',
          createdAt: DateTime(2026, 11, 26),
          cards: [
            Flashcard(
                question: 'What is JSON used for?',
                answer: 'Representing structured data as text.'),
            Flashcard(
                question: 'What does an API service do?',
                answer: 'Handles communication with an external system.'),
            Flashcard(
                question: 'What does offline persistence provide?',
                answer:
                    'Saved data that survives restarting the app without internet.'),
            Flashcard(
                question: 'What does a provider notify?',
                answer: 'Listening UI when shared application state changes.'),
            Flashcard(
                question: 'Why separate models from screens?',
                answer: 'To keep data independent of presentation.'),
          ],
          lastStudyScore: 60,
        ),
      ];
}
