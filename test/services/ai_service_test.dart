import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:starter_flutter/services/ai_service.dart';
import 'package:starter_flutter/services/camera_service.dart';

String reply(Object cards) => jsonEncode({
      'choices': [
        {
          'finish_reason': 'stop',
          'message': {'content': jsonEncode(cards)}
        }
      ]
    });
AiService service(MockClientHandler handler) => AiService(
    apiKey: 'test-key',
    model: 'test-model',
    createClient: () => MockClient(handler));
final rows =
    List.generate(5, (i) => {'question': 'Frage $i?', 'answer': 'Lösung $i'});

void main() {
  test('OpenAI sends text or a photo to Chat Completions and parses its array',
      () async {
    for (final image in [false, true]) {
      final ai = service((req) async {
        expect(
            req.url.toString(), 'https://api.openai.com/v1/chat/completions');
        expect(req.headers['Authorization'], 'Bearer test-key');
        final data = jsonDecode(req.body);
        expect(data['model'], 'test-model');
        final content = data['messages'].last['content'];
        expect(
            content,
            image
                ? [
                    {
                      'type': 'image_url',
                      'image_url': {'url': 'data:image/png;base64,AQI='}
                    }
                  ]
                : 'Zellen');
        return http.Response.bytes(utf8.encode(reply(rows)), 200);
      });
      final cards = await ai.generate(
          text: image ? null : 'Zellen',
          photo: image
              ? StudyPhoto(Uint8List.fromList([1, 2]), 'image/png')
              : null);
      expect(cards.length, 5);
      expect(cards.last.answer, 'Lösung 4');
    }
  });

  test('Malformed, blocked, incomplete and oversized results are rejected',
      () async {
    for (final body in [
      'bad json',
      '{}',
      jsonEncode({
        'choices': [
          {'finish_reason': 'length'}
        ]
      }),
      reply(rows.take(4).toList()),
      reply([...rows, ...rows, rows.first]),
      reply([
        ...rows,
        {'question': '   ', 'answer': 'A'}
      ]),
      reply([
        ...rows,
        {'question': 'Q'}
      ])
    ]) {
      final ai = service((_) async => http.Response(body, 200));
      await expectLater(
          ai.generate(text: 'notes'), throwsA(isA<GenerationException>()));
    }
  });

  test(
      'Network, timeout, invalid key and quota failures have actionable messages',
      () async {
    for (final (handler, message) in <(MockClientHandler, String)>[
      ((_) async => throw http.ClientException('offline'), 'internet'),
      ((_) async => throw TimeoutException('expired'), 'too long'),
      ((_) async => http.Response('{}', 403), 'API key'),
      ((_) async => http.Response('{}', 429), 'quota'),
    ]) {
      await expectLater(
          service(handler).generate(text: 'notes'),
          throwsA(isA<GenerationException>()
              .having((e) => e.message, 'message', contains(message))));
    }
  });
}
