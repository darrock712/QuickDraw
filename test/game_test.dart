import 'dart:convert';
import 'dart:math';

import 'package:cse340_final/helpers/image_retriever.dart';
import 'package:cse340_final/helpers/offline_pictures.dart';
import 'package:cse340_final/providers/game_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String photos(int n) => jsonEncode([
      for (var i = 0; i < n; i++)
        {'urls': {'regular': 'https://example.com/$i.jpg'}, 'alt_description': i == 0 ? null : 'photo $i'},
    ]);

Future<GameProvider> loaded(GameProvider game) async {
  while (game.isLoading) {
    await Future<void>.delayed(const Duration(milliseconds: 1));
  }
  return game;
}

GameProvider online(MockClientHandler handler) => GameProvider(client: MockClient(handler), accessKey: 'test-key', random: Random(1));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a photo without a description does not break the round', () {
    expect(parseImageResults(photos(2), 'cats'), {
      'https://example.com/0.jpg': 'Photo of cats',
      'https://example.com/1.jpg': 'photo 1',
    });
  });

  test('search prompts lose their line endings and blank lines', () {
    expect(GameProvider.parseQueries('Apple\r\nTeddy bear\r\n\r\n'), ['Apple', 'Teddy bear']);
  });

  test('a round has four photos and one of them is right', () async {
    final game = await loaded(online((request) async {
      expect(request.headers['Authorization'], 'Client-ID test-key');
      expect(request.url.query, isNot(contains('test-key'))); // keys in urls end up in logs
      expect(request.url.queryParameters['query'], isNot(contains('\r')));
      return http.Response(photos(4), 200);
    }));
    expect(game.images, hasLength(4));
    expect(game.images, everyElement(isA<Image>()));
    expect(game.images, contains(game.correctImage));
    expect(game.guessedImage, isNull);
  });

  for (final (why, handler) in <(String, MockClientHandler)>[
    ('over the limit', (_) async => http.Response('Rate Limit Exceeded', 403)),
    ('offline', (_) async => throw http.ClientException('no internet')),
    ('too few photos', (_) async => http.Response(photos(2), 200)),
  ]) {
    test('falls back to built-in pictures: $why', () async {
      final game = await loaded(online(handler));
      expect(game.images, hasLength(4));
      expect(game.images.whereType<Image>(), isEmpty);
      expect(game.correctImage, isNotNull);
    });
  }

  test('plays without a key and never repeats a set back to back', () async {
    final game = await loaded(GameProvider(client: MockClient((_) => fail('no key, no request')), accessKey: '', random: Random(2)));
    Set<Key?> keys() => game.images.map((image) => image.key).toSet();
    for (var i = 0; i < 40; i++) {
      final before = keys();
      await game.getImage();
      expect(keys(), hasLength(4));
      expect(keys().intersection(before), isEmpty);
    }
  });

  test('guessing and scoring', () async {
    final game = await loaded(GameProvider(accessKey: '', random: Random(3)));
    final right = game.images.indexOf(game.correctImage!);
    game.guessImageIndex = right;
    expect(game.guessedImage, game.correctImage);
    game.guessImageIndex = (right + 1) % 4;
    expect(game.guessedImage, isNot(game.correctImage));

    game.updateScore(true);
    game.updateScore(false);
    expect(game.score, 1);
    game.resetScore();
    expect(game.score, 0);
  });

  test('built-in sets each have four different pictures', () {
    expect(offlineSets, everyElement(hasLength(4)));
    final all = offlineSets.expand((set) => set.keys);
    expect(all.toSet(), hasLength(all.length));
  });
}
