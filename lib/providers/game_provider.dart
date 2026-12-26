import 'dart:math';

import 'package:cse340_final/helpers/image_retriever.dart';
import 'package:cse340_final/helpers/offline_pictures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;

/// Holds a game: the four pictures of the round, which one is right, the guess and the score.
class GameProvider extends ChangeNotifier {
  /// Tests pass in their own [client], [accessKey] and [random].
  GameProvider({http.Client? client, String accessKey = unsplashAccessKey, Random? random})
      : _client = client ?? http.Client(),
        _accessKey = accessKey,
        _random = random ?? Random() {
    getImage();
  }

  final http.Client _client;
  final String _accessKey;
  final Random _random;

  List<String> _queries = [];
  final List<Widget> _images = [];
  bool _isLoading = true;
  bool _disposed = false;
  int _correctImageIndex = -1;
  int _guessImageIndex = -1;
  int _currScore = 0;
  int _offlineSet = -1;

  /// Null until the round has loaded.
  Widget? get correctImage => _imageAt(_correctImageIndex);

  /// Null until the player has guessed.
  Widget? get guessedImage => _imageAt(_guessImageIndex);

  Widget? _imageAt(int index) => index >= 0 && index < _images.length ? _images[index] : null;

  set guessImageIndex(int i) => _guessImageIndex = i;

  List<Widget> get images => _images;
  int get score => _currScore;
  bool get isLoading => _isLoading;

  /// Search prompts, one per line. The file has Windows line endings, so each line is trimmed.
  static List<String> parseQueries(String file) =>
      file.split('\n').map((line) => line.trim()).where((line) => line.isNotEmpty).toList();

  /// Loads the pictures for the next round. Falls back to the built-in ones when there is no key or
  /// Unsplash can't be reached, so a round can always be played.
  Future<void> getImage() async {
    _isLoading = true;
    _correctImageIndex = -1;
    _guessImageIndex = -1;
    _images.clear();
    // Not notifying here: screens call this while they are being replaced.

    List<Widget>? round;
    if (_accessKey.isNotEmpty) {
      try {
        if (_queries.isEmpty) _queries = parseQueries(await rootBundle.loadString('assets/queries.txt'));
        final photos = await getImages(_queries[_random.nextInt(_queries.length)], client: _client, accessKey: _accessKey);
        round = [for (final MapEntry(:key, :value) in photos.entries) _photo(key, value)];
      } catch (e) {
        debugPrint('Using built-in pictures: $e');
      }
    }
    round ??= _offlineRound();
    if (_disposed) return;

    _images.addAll(round);
    _correctImageIndex = _random.nextInt(_images.length);
    _isLoading = false;
    notifyListeners();
  }

  /// Never the same set twice in a row.
  List<Widget> _offlineRound() {
    var next = _random.nextInt(offlineSets.length - (_offlineSet < 0 ? 0 : 1));
    if (_offlineSet >= 0 && next >= _offlineSet) next++;
    _offlineSet = next;
    final set = offlineSets[next].entries.toList()..shuffle(_random);
    return [for (final MapEntry(:key, :value) in set) _emoji(key, value)];
  }

  Widget _photo(String url, String label) => Image.network(
        url,
        height: 400,
        width: 400,
        fit: BoxFit.cover,
        semanticLabel: label,
        loadingBuilder: (context, child, progress) => progress == null ? child : const CircularProgressIndicator(),
      );

  Widget _emoji(String emoji, String label) => Semantics(
        key: ValueKey(emoji),
        image: true,
        label: label,
        child: ExcludeSemantics(
          child: Container(
            height: 280,
            width: 280,
            alignment: Alignment.center,
            color: const Color(0xFFF2F2F2),
            child: Text(emoji, style: const TextStyle(fontSize: 160)),
          ),
        ),
      );

  void updateScore(bool isCorrect) {
    if (isCorrect) _currScore++;
  }

  /// Used when a new game starts.
  void resetScore() => _currScore = 0;

  @override
  void dispose() {
    _disposed = true;
    _client.close();
    super.dispose();
  }
}
