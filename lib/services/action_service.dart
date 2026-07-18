import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'auth_service.dart';

class ActionService {
  final AuthService authService;
  final http.Client client;

  ActionService({required this.authService, http.Client? client})
      : client = client ?? http.Client();

  Future<Map<String, String>> _getHeaders() async {
    final cookie = await authService.getCookie();
    if (cookie == null || cookie.isEmpty) {
      throw Exception('Not authenticated');
    }
    return {
      'Cookie': cookie,
      'User-Agent': 'Mozilla/5.0 (compatible; HackerNewsApp/1.0)',
    };
  }

  Future<bool> upvote(int itemId) async {
    final headers = await _getHeaders();
    
    // First, fetch the item page to get the auth token
    final itemUrl = 'https://news.ycombinator.com/item?id=$itemId';
    final response = await client.get(Uri.parse(itemUrl), headers: headers);
    
    if (response.statusCode != 200) return false;
    
    final document = html_parser.parse(response.body);
    
    // Find the upvote link: <a id="up_12345" href="vote?id=12345&how=up&auth=XXXXX&goto=...">
    final upvoteAnchor = document.getElementById('up_$itemId');
    if (upvoteAnchor == null) {
      // Might already be upvoted, or we don't have permission
      return false;
    }
    
    final href = upvoteAnchor.attributes['href'];
    if (href == null) return false;
    
    final voteUrl = 'https://news.ycombinator.com/$href';
    final voteResponse = await client.get(Uri.parse(voteUrl), headers: headers);
    
    return voteResponse.statusCode == 200 || voteResponse.statusCode == 302;
  }

  Future<bool> comment(int parentId, String text) async {
    final headers = await _getHeaders();
    headers['Content-Type'] = 'application/x-www-form-urlencoded';
    
    // Fetch the item page to get the hmac
    final itemUrl = 'https://news.ycombinator.com/item?id=$parentId';
    final response = await client.get(Uri.parse(itemUrl), headers: headers);
    
    if (response.statusCode != 200) return false;
    
    final document = html_parser.parse(response.body);
    final hmacInput = document.querySelector('input[name="hmac"]');
    if (hmacInput == null) return false;
    
    final hmac = hmacInput.attributes['value'] ?? '';
    
    final commentResponse = await client.post(
      Uri.parse('https://news.ycombinator.com/comment'),
      headers: headers,
      body: {
        'parent': parentId.toString(),
        'goto': 'item?id=$parentId',
        'hmac': hmac,
        'text': text,
      },
    );
    
    return commentResponse.statusCode == 200 || commentResponse.statusCode == 302;
  }

  Future<bool> submitPost(String title, String url, String text) async {
    final headers = await _getHeaders();
    headers['Content-Type'] = 'application/x-www-form-urlencoded';
    
    // Fetch the submit page to get fnid
    final submitUrl = 'https://news.ycombinator.com/submit';
    final response = await client.get(Uri.parse(submitUrl), headers: headers);
    
    if (response.statusCode != 200) return false;
    
    final document = html_parser.parse(response.body);
    final fnidInput = document.querySelector('input[name="fnid"]');
    if (fnidInput == null) return false;
    
    final fnid = fnidInput.attributes['value'] ?? '';
    
    final postResponse = await client.post(
      Uri.parse('https://news.ycombinator.com/r'),
      headers: headers,
      body: {
        'fnid': fnid,
        'fnop': 'submit-page',
        'title': title,
        'url': url,
        'text': text,
      },
    );
    
    return postResponse.statusCode == 200 || postResponse.statusCode == 302;
  }

  Future<bool> deletePost(int itemId) async {
    final headers = await _getHeaders();
    headers['Content-Type'] = 'application/x-www-form-urlencoded';
    
    // The delete process usually requires going to delete-confirm page, grabbing hmac, and posting
    final confirmUrl = 'https://news.ycombinator.com/delete-confirm?id=$itemId&goto=news';
    final response = await client.get(Uri.parse(confirmUrl), headers: headers);
    
    if (response.statusCode != 200) return false;
    
    final document = html_parser.parse(response.body);
    final hmacInput = document.querySelector('input[name="hmac"]');
    if (hmacInput == null) return false;
    
    final hmac = hmacInput.attributes['value'] ?? '';
    
    final fnidInput = document.querySelector('input[name="fnid"]');
    final fnid = fnidInput?.attributes['value'] ?? '';

    final actualDeleteResponse = await client.post(
      Uri.parse('https://news.ycombinator.com/r'),
      headers: headers,
      body: {
        'fnid': fnid,
        'fnop': 'delete-confirm',
        'hmac': hmac,
        'd': 'yes', // yes button value
      },
    );
    
    return actualDeleteResponse.statusCode == 200 || actualDeleteResponse.statusCode == 302;
  }
}
