import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import '../models/card_deck.dart';

class StorageService {
  final String? directory;
  StorageService({this.directory});

  Future<Box<String>> _open() async {
    final path = directory ?? (await getApplicationSupportDirectory()).path;
    return Hive.openBox<String>('studysnap_decks', path: path);
  }

  Future<List<CardDeck>> load() async {
    final box = await _open();
    return box.values
        .map((value) => CardDeck.fromJson(jsonDecode(value)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Each deck gets one Hive entry, including its cards and latest score.
  Future<void> save(CardDeck deck) async {
    final box = await _open();
    await box.put(deck.id, jsonEncode(deck.toJson()));
  }

  Future<void> delete(String id) async {
    final box = await _open();
    await box.delete(id);
  }
}
