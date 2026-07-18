import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/item.dart';

class ApiService {
  static const String _baseUrl = 'https://hacker-news.firebaseio.com/v0';

  final http.Client client;

  ApiService({http.Client? client}) : client = client ?? http.Client();

  Future<List<int>> getTopStories() async {
    final response = await client.get(Uri.parse('$_baseUrl/topstories.json'));
    if (response.statusCode == 200) {
      return List<int>.from(json.decode(response.body));
    } else {
      throw Exception('Failed to load top stories');
    }
  }

  Future<List<int>> getNewStories() async {
    final response = await client.get(Uri.parse('$_baseUrl/newstories.json'));
    if (response.statusCode == 200) {
      return List<int>.from(json.decode(response.body));
    } else {
      throw Exception('Failed to load new stories');
    }
  }

  Future<Item> getItem(int id) async {
    final response = await client.get(Uri.parse('$_baseUrl/item/$id.json'));
    if (response.statusCode == 200) {
      final jsonBody = json.decode(response.body);
      if (jsonBody == null) {
        throw Exception('Item $id is null');
      }
      return Item.fromJson(jsonBody);
    } else {
      throw Exception('Failed to load item $id');
    }
  }

  // Helper method to fetch multiple items in parallel
  Future<List<Item>> getItems(List<int> ids) async {
    final futures = ids.map((id) => getItem(id));
    return await Future.wait(futures);
  }
}
