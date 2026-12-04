import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/flashcard.dart';
import 'camera_service.dart';

class GenerationException implements Exception {
  final String message;
  const GenerationException(this.message);
}

class AiService {
  final String apiKey;
  final String model;
  final http.Client Function() _createClient;
  AiService(
      {this.apiKey = AppConfig.apiKey,
      this.model = AppConfig.model,
      http.Client Function()? createClient})
      : _createClient = createClient ?? http.Client.new;

  static const _instructions =
      'Create 5 to 10 useful question/answer flashcards from the supplied notes, photo or topic. '
      'Use the language of the material. Return only a JSON array with question and answer strings, without Markdown. '
      'If a photo is unreadable, return an empty array instead of inventing facts.';

  Map<String, Object> _requestBody(String? text, StudyPhoto? photo) {
    final content = photo == null
        ? text
        : [
            {
              'type': 'image_url',
              'image_url': {
                'url':
                    'data:${photo.mimeType};base64,${base64Encode(photo.bytes)}'
              }
            }
          ];
    return {
      'model': model,
      'messages': [
        {'role': 'system', 'content': _instructions},
        {'role': 'user', 'content': content},
      ],
      'max_completion_tokens': 2200,
    };
  }

  Future<List<Flashcard>> generate({String? text, StudyPhoto? photo}) async {
    if (apiKey.trim().isEmpty) {
      throw const GenerationException(
          'Set OPENAI_API_KEY in your Flutter run configuration and restart the app.');
    }
    final client = _createClient();
    try {
      final response = await client
          .post(
            Uri.https('api.openai.com', '/v1/chat/completions'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: jsonEncode(_requestBody(text, photo)),
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode != 200) {
        final message = switch (response.statusCode) {
          400 ||
          401 ||
          403 =>
            'OpenAI rejected the request. Check the API key, model access and input.',
          404 =>
            'The configured OpenAI model is unavailable. Check the model ID and try again.',
          429 =>
            'OpenAI request limit was reached. Check the quota or try again later.',
          _ => 'OpenAI is unavailable. Try again later.',
        };
        throw GenerationException(message);
      }
      return _parse(utf8.decode(response.bodyBytes));
    } on TimeoutException {
      throw const GenerationException(
          'OpenAI took too long to respond. Try again.');
    } on http.ClientException {
      throw const GenerationException(
          'Could not reach OpenAI. Check your internet connection and try again.');
    } on FormatException {
      throw const GenerationException(
          'OpenAI returned an unreadable response. Try generating again.');
    } finally {
      client.close();
    }
  }

  List<Flashcard> _parse(String body) {
    final envelope = jsonDecode(body);
    if (envelope is! Map || envelope['choices'] is! List) {
      throw const FormatException('Missing choices');
    }
    final choices = envelope['choices'] as List;
    if (choices.isEmpty) throw const FormatException('Empty response');
    final choice = choices.first;
    if (choice is! Map || choice['finish_reason'] != 'stop') {
      throw const GenerationException(
          'OpenAI could not finish the deck. Try clearer notes or another photo.');
    }
    final message = choice['message'];
    if (message is! Map || message['content'] is! String) {
      throw const FormatException('Missing message');
    }

    // The message contains a second piece of JSON: the list of cards.
    final items = jsonDecode(message['content']);
    if (items is! List || items.length < 5 || items.length > 10) {
      throw const GenerationException(
          'Expected 5–10 cards. Try clearer notes or another photo.');
    }
    final cards = <Flashcard>[];
    for (final item in items) {
      if (item is! Map) throw const FormatException('Invalid card');
      final question = item['question'];
      final answer = item['answer'];
      if (question is! String ||
          question.trim().isEmpty ||
          answer is! String ||
          answer.trim().isEmpty) {
        throw const FormatException('Incomplete card');
      }
      cards.add(Flashcard(question: question.trim(), answer: answer.trim()));
    }
    return cards;
  }
}
