import 'dart:convert';
import 'package:http/http.dart' as http;

// Unsplash access key, passed in at build time so it is never committed:
//   flutter run --dart-define=UNSPLASH_ACCESS_KEY=your_key
// Without one, the game uses its built-in pictures (see offline_pictures.dart).
const String unsplashAccessKey = String.fromEnvironment('UNSPLASH_ACCESS_KEY');

/// Turns an Unsplash response into image url -> description.
/// Many photos have no description, so those get a general one built from the search [query].
Map<String, String> parseImageResults(String responseBody, String query) {
  final photos = (jsonDecode(responseBody) as List).cast<Map<String, dynamic>>();
  return {
    for (final photo in photos)
      (photo['urls'] as Map<String, dynamic>)['regular'] as String: photo['alt_description'] as String? ?? 'Photo of $query',
  };
}

/// Gets 4 image urls and their descriptions for a search [query].
/// Throws if Unsplash refuses the request (bad key, over the hourly limit) or sends fewer than 4.
Future<Map<String, String>> getImages(String query, {required http.Client client, required String accessKey}) async {
  final url = Uri.https('api.unsplash.com', '/photos/random', {'query': query, 'count': '4'});
  final response = await client
      .get(url, headers: {'Authorization': 'Client-ID $accessKey'})
      .timeout(const Duration(seconds: 10));
  if (response.statusCode != 200) {
    throw http.ClientException('Unsplash answered ${response.statusCode}', url);
  }
  final images = parseImageResults(response.body, query);
  if (images.length < 4) throw http.ClientException('Only ${images.length} pictures for "$query"', url);
  return images;
}
