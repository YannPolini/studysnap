import 'flashcard.dart';

class CardDeck {
  final String id;
  final String title;
  final DateTime createdAt;
  final List<Flashcard> cards;

  /// Percentage correct (0–100), or null if the deck has not been studied yet.
  final double? lastStudyScore;

  CardDeck({
    required this.id,
    required this.title,
    required this.createdAt,
    required List<Flashcard> cards,
    this.lastStudyScore,
  }) : cards = List<Flashcard>.unmodifiable(cards);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt.toIso8601String(),
      'cards': cards.map((card) => card.toJson()).toList(),
      'lastStudyScore': lastStudyScore,
    };
  }

  factory CardDeck.fromJson(Map<String, dynamic> json) {
    return CardDeck(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      cards: (json['cards'] as List<dynamic>)
          .map((card) => Flashcard.fromJson(card as Map<String, dynamic>))
          .toList(),
      lastStudyScore: (json['lastStudyScore'] as num?)?.toDouble(),
    );
  }
}
