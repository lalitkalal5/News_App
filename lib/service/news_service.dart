import 'dart:convert';
import 'package:http/http.dart' as http;

class NewsService {
  static const String _apiKey ="0a1f94413f1043a6b0a4e07a20300388"; // Replace with your own API key
  static const String _baseUrl = "https://newsapi.org/v2";

  /// Fetch top headlines for a specific category (default = general)
  static Future<List<Map<String, String>>> fetchTopHeadlines(
      {String category = "general"}) async {
    final url = Uri.parse(
        "$_baseUrl/top-headlines?country=us&category=$category&apiKey=$_apiKey");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      List articles = data["articles"];
      return articles.map<Map<String, String>>((article) {
        return {
          "title": article["title"]?.toString() ?? "No title",
          "description": article["description"]?.toString() ??
              "No description available",
          "imageUrl": article["urlToImage"]?.toString() ??
              "https://via.placeholder.com/300.png?text=No+Image",
        };
      }).toList();
    } else {
      throw Exception("Failed to load news: ${response.statusCode}");
    }
  }

  /// Fetch news for multiple categories at once
  static Future<Map<String, List<Map<String, String>>>> fetchNewsByCategories(
      List<String> categories) async {
    final Map<String, List<Map<String, String>>> categoryNews = {};

    try {
      for (var category in categories) {
        final url = Uri.parse(
            "$_baseUrl/top-headlines?country=us&category=$category&apiKey=$_apiKey");

        final response = await http.get(url);

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);

          List articles = data["articles"];
          final List<Map<String, String>> parsedArticles =
              articles.map<Map<String, String>>((article) {
            return {
              "title": article["title"]?.toString() ?? "No title",
              "description": article["description"]?.toString() ??
                  "No description available",
              "imageUrl": article["urlToImage"]?.toString() ??
                  "https://via.placeholder.com/300.png?text=No+Image",
            };
          }).toList();

          categoryNews[category] = parsedArticles;
        } else {
          // If API fails for this category, add empty list
          categoryNews[category] = [];
        }
      }

      return categoryNews; // ✅ Always return something
    } catch (e) {
      // In case of error, return empty map
      return {};
    }
  }

  static Future<List<Map<String, String>>> searchNews(String query) async {
  final url = Uri.parse("$_baseUrl/everything?q=$query&apiKey=$_apiKey");

  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);

    List articles = data["articles"];
    return articles.map<Map<String, String>>((article) {
      return {
        "title": article["title"] ?? "No title",
        "description": article["description"] ?? "No description available",
        "imageUrl": article["urlToImage"] ??
            "https://via.placeholder.com/300.png?text=No+Image",
      };
    }).toList();
  } else {
    throw Exception("Failed to search news: ${response.statusCode}");
  }
}

}
