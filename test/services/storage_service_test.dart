import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:starter_flutter/providers/deck_provider.dart';
import 'package:starter_flutter/services/storage_service.dart';
import '../test_services.dart';

void main() {
  test('Cards, the latest score and deletion survive a database restart',
      () async {
    final dir = await Directory.systemTemp.createTemp('studysnap_test_');
    addTearDown(() async {
      await Hive.close();
      await dir.delete(recursive: true);
    });
    Future<DeckProvider> restart() async {
      await Hive.close();
      final provider = DeckProvider(
          storage: StorageService(directory: dir.path), ai: TestAi());
      await provider.load();
      expect(provider.ready, isTrue);
      return provider;
    }

    final first = await restart();
    expect(first.decks, isEmpty);
    expect(await first.generate(title: 'Review', text: 'Dart'), isTrue);
    final deck = first.decks.single;
    final second = await restart();
    expect(second.decks.single.toJson(), deck.toJson());
    await second.recordStudyScore(deck.id, 80);
    await second.recordStudyScore(deck.id, 40);
    final third = await restart();
    expect(third.decks.single.lastStudyScore, 40);
    await third.deleteDeck(deck.id);
    expect((await restart()).decks, isEmpty);
  });
}
