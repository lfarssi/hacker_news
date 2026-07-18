import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _loginUrl = 'https://news.ycombinator.com/login';
  static const String _cookieKey = 'hn_user_cookie';

  final http.Client client;

  AuthService({http.Client? client}) : client = client ?? http.Client();

  Future<String?> getCookie() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_cookieKey);
  }

  Future<bool> isLoggedIn() async {
    final cookie = await getCookie();
    return cookie != null && cookie.isNotEmpty;
  }

  Future<bool> login(String username, String password) async {
    final response = await client.post(
      Uri.parse(_loginUrl),
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'acct': username,
        'pw': password,
        'goto': 'news',
      },
    );

    // HN usually redirects (302) on successful login and sets the 'user' cookie.
    final setCookieHeader = response.headers['set-cookie'];
    
    if (setCookieHeader != null && setCookieHeader.contains('user=')) {
      // Extract the user cookie
      final RegExp cookieRegExp = RegExp(r'user=([^;]+)');
      final match = cookieRegExp.firstMatch(setCookieHeader);
      
      if (match != null) {
        final cookieValue = match.group(0); // e.g., 'user=abc1234'
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_cookieKey, cookieValue!);
        return true;
      }
    }

    return false;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cookieKey);
  }
}
