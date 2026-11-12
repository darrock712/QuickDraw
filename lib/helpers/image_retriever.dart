import 'dart:convert';
import 'package:http/http.dart' as http;

// Unsplash access key, passed in at build time so it is never committed:
//   flutter run --dart-define=UNSPLASH_ACCESS_KEY=your_key
const String unsplashAccessKey = String.fromEnvironment('UNSPLASH_ACCESS_KEY');
List<String> apiKeys = [unsplashAccessKey];
int apiIndex = 0;

// Fetch 4 images from unsplash API given a search prompt (query)
// Parameters:
//   - http.Client client
//   - String query search request/prompt
// Returns:
//   - A Future http.Response
Future<http.Response> fetchImages(http.Client client, String query) async {
  final response = client.get(Uri.parse('https://api.unsplash.com/photos/random?query=$query&count=4&client_id=${apiKeys[apiIndex]}'));
  
  // cycle through the api keys
  if (apiIndex < apiKeys.length - 2) {
    apiIndex ++;
  } else {
    apiIndex = 0;
  }

  return response;
}

// Convert unsplash response to the images
// Parameters:
//   - String response to parse
// Returns:
//   - Map<String, String> with image urls and the alt description for the image
Map<String, String> _parseImageResults(String responseBody){
  final response = jsonDecode(responseBody) as List;
  final images = response.map<String>((item) => item['urls']['regular']).toList();
  final labels = response.map<String>((item) => item['alt_description']).toList();
  
  return Map.fromIterables(images, labels);
}

// Get 4 image urls and semantic labels for the query
// Parameters:
//   - String query to search
// Returns
//   - Future<Map<String, String>> with image urls and semantic labels
Future<Map<String, String>> getImages(String query) async {
  final client = http.Client();
  final response = await fetchImages(client, query);
  return _parseImageResults(response.body);
}
