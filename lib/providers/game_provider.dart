import 'dart:math';

import 'package:cse340_final/helpers/image_retriever.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;

// Provider for game data 
class GameProvider extends ChangeNotifier {

  // Map to store image information: urls and semantic laabels
  Map<String, String> _imageUrls = {};
  // List of 4 images for the round
  final List<Image> _images = [];
  // bool for if we are still retrieving images
  bool _isLoading = true;

  // List of queries/search prompts
  late final List<String> _queries;
  // Random used to randomize correct image index + search query
  final Random _random = Random();
  // index for teh correct image
  int _correctImageIndex = -1;
  // index for the guessed image
  int _guessImageIndex = -1;
  // current score for the whole game
  int _currScore = 0;

  // Constructor for GameProvider
  GameProvider() {
    getInitialData();
  }

  // get the correctImage as an Image
  Image? get correctImage {
    if(_correctImageIndex < 0) {
      return null;
    }else {
      return _images[_correctImageIndex];}
  }

  // get the guessed image as an Image
  Image? get guessedImage {
    if (_images.isEmpty) {
      return null;
    }
    return _images[_guessImageIndex];
  }

  // set the index for the guessed image
  set guessImageIndex(int i) {_guessImageIndex = i;}

  // get the list of Images for the round
  List<Image> get images {return _images;}

  // get the current score
  int get score {return _currScore;}

  // get if we're still loading images
  bool get isLoading => _isLoading;

  // fetch the queries from the file in assets as a list of strings
  fetchFileData() async{
    String responseText;
    responseText = await rootBundle.loadString('assets/queries.txt');
    _queries = responseText.split('\n');
  }

  // Get the initial data required when we first start the app (first round of images and queries)
  void getInitialData() async {
    await fetchFileData();
    getImage();
    notifyListeners();
  }

  // Get the images for each round
  void getImage() async {
    _isLoading = true;
    notifyListeners();

    try {
      _correctImageIndex = -1;
      _imageUrls.clear();
      _images.clear();
      var queryIndex = _random.nextInt(_queries.length);
      debugPrint("query: ${_queries[queryIndex]}");
      _imageUrls = await getImages(_queries[queryIndex]);
      for(String url in _imageUrls.keys) {
        _images.add(Image.network(
          url,
          height: 400,
          width: 400,
          fit: BoxFit.cover,
          semanticLabel: _imageUrls[url],
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              return child;
            } else {
              return const CircularProgressIndicator();
            }
          }
        ));
      }
      
      _correctImageIndex = _random.nextInt(_images.length);
    } catch (e) {
      debugPrint('Error fetching images: $e');
      _images.clear();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update the score only if the bool isCorrect parameter is true
  void updateScore(bool isCorrect) {
    if (isCorrect) {
      _currScore++;
    }
  }

  // reset the score (used when we start a new game)
  void resetScore() {
    _currScore = 0;
  }
}