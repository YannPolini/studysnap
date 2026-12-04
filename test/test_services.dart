import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:starter_flutter/app.dart';
import 'sample_decks.dart';
import 'package:starter_flutter/models/card_deck.dart';
import 'package:starter_flutter/models/flashcard.dart';
import 'package:starter_flutter/providers/deck_provider.dart';
import 'package:starter_flutter/services/ai_service.dart';
import 'package:starter_flutter/services/camera_service.dart';
import 'package:starter_flutter/services/storage_service.dart';

class MemoryStorage extends StorageService {
  final List<CardDeck> saved;
  MemoryStorage(this.saved);
  @override
  Future<List<CardDeck>> load() async => [...saved];
  @override
  Future<void> save(CardDeck deck) async {
    saved.removeWhere((item) => item.id == deck.id);
    saved.add(deck);
  }

  @override
  Future<void> delete(String id) async =>
      saved.removeWhere((item) => item.id == id);
}

class TestAi extends AiService {
  @override
  Future<List<Flashcard>> generate({String? text, StudyPhoto? photo}) async =>
      SampleDecks.flutterCards();
}

class TestCamera extends CameraService {
  @override
  Future<StudyPhoto?> recover() async => null;
  @override
  Future<StudyPhoto?> pick(ImageSource source) async => StudyPhoto(
      base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a/lkAAAAASUVORK5CYII='),
      'image/png');
}

StudySnapApp testApp(
        {List<CardDeck>? decks, AiService? ai, CameraService? camera}) =>
    StudySnapApp(
        deckProvider: DeckProvider(
            storage: MemoryStorage(decks ?? SampleDecks.create()),
            ai: ai ?? TestAi()),
        cameraService: camera ?? TestCamera());
