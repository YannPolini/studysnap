import 'package:flutter/foundation.dart';

import '../models/card_deck.dart';
import '../services/ai_service.dart';
import '../services/camera_service.dart';
import '../services/storage_service.dart';

class DeckProvider extends ChangeNotifier {
  final StorageService _storage;
  final AiService _ai;
  List<CardDeck> _decks = [];
  bool loading = false;
  bool ready = false;
  bool generating = false;
  String? loadError;
  String? generationError;

  DeckProvider({StorageService? storage, AiService? ai})
      : _storage = storage ?? StorageService(),
        _ai = ai ?? AiService();

  List<CardDeck> get decks => List.unmodifiable(_decks);
  int get totalCards =>
      _decks.fold(0, (total, deck) => total + deck.cards.length);

  Future<void> load() async {
    if (loading || ready) return;
    loading = true;
    loadError = null;
    notifyListeners();
    try {
      _decks = await _storage.load();
      ready = true;
    } catch (_) {
      loadError = 'Could not open your saved decks. Try loading them again.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> generate(
      {required String title, String? text, StudyPhoto? photo}) async {
    if (!ready || generating) return false;
    generating = true;
    generationError = null;
    notifyListeners();
    try {
      final cards = await _ai.generate(text: text, photo: photo);
      final now = DateTime.now();
      final deck = CardDeck(
          id: now.microsecondsSinceEpoch.toString(),
          title: title.trim(),
          createdAt: now,
          cards: cards);
      // Save first so Home only shows decks that are on the device.
      await _storage.save(deck);
      _decks.insert(0, deck);
      return true;
    } on GenerationException catch (error) {
      generationError = error.message;
      return false;
    } catch (_) {
      generationError =
          'Could not create or save this deck. Check device storage and try again.';
      return false;
    } finally {
      generating = false;
      notifyListeners();
    }
  }

  // Finish score writes and deletions in the order the user requested them.
  Future<void> _pendingWrite = Future.value();

  Future<void> _writeInOrder(Future<void> Function() write) {
    final result = _pendingWrite.then((_) => write());
    _pendingWrite = result.catchError((Object _) {});
    return result;
  }

  Future<void> recordStudyScore(String id, double score) =>
      _writeInOrder(() async {
        final deck = _decks.firstWhere((deck) => deck.id == id);
        final updated = CardDeck(
            id: id,
            title: deck.title,
            createdAt: deck.createdAt,
            cards: deck.cards,
            lastStudyScore: score);
        await _storage.save(updated);
        final index = _decks.indexWhere((deck) => deck.id == id);
        _decks[index] = updated;
        notifyListeners();
      });

  Future<void> deleteDeck(String id) => _writeInOrder(() async {
        await _storage.delete(id);
        _decks.removeWhere((deck) => deck.id == id);
        notifyListeners();
      });
}
