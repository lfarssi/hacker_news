import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/item.dart';

class ApiService {
  static const String _baseUrl = 'https://hacker-news.firebaseio.com/v0';

  final http.Client client;

  ApiService({http.Client? client}) : client = client ?? http.Client();

  Future<dynamic> _getJson(String path) async {
    final response = await client.get(Uri.parse('$_baseUrl/$path'));
    if (response.statusCode != 200) {
      throw Exception('Failed to load $path');
    }

    return json.decode(response.body);
  }

  Future<List<int>> _getStoryIds(String path) async {
    return List<int>.from(await _getJson(path));
  }

  Future<List<int>> getTopStories() async {
    return _getStoryIds('topstories.json');
  }

  Future<List<int>> getNewStories() async {
    return _getStoryIds('newstories.json');
  }

  Future<Item> getItem(int id) async {
    final jsonBody = await _getJson('item/$id.json');
    if (jsonBody == null) {
      throw Exception('Item $id is null');
    }

    return Item.fromJson(jsonBody);
  }

  Future<List<Item>> getItems(List<int> ids) async {
    return Future.wait(ids.map(getItem));
  }
}
