import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/action_service.dart';

class AppState extends ChangeNotifier {
  final ApiService apiService = ApiService();
  final AuthService authService = AuthService();
  late final ActionService actionService;

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  List<int> _topStoryIds = [];
  List<int> get topStoryIds => _topStoryIds;

  bool _isLoadingStories = false;
  bool get isLoadingStories => _isLoadingStories;

  AppState() {
    actionService = ActionService(authService: authService);
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await _loadLoginState();
    await fetchTopStories();
  }

  Future<void> _loadLoginState() async {
    _setLoggedIn(await authService.isLoggedIn());
  }

  void _setLoggedIn(bool value) {
    _isLoggedIn = value;
    notifyListeners();
  }

  void _setLoadingStories(bool value) {
    _isLoadingStories = value;
    notifyListeners();
  }

  Future<void> fetchTopStories() async {
    _setLoadingStories(true);
    try {
      _topStoryIds = await apiService.getTopStories();
    } catch (e) {
      debugPrint('Failed to load top stories: $e');
    } finally {
      _setLoadingStories(false);
    }
  }

  Future<bool> login(String username, String password) async {
    final success = await authService.login(username, password);
    if (success) {
      _setLoggedIn(true);
    }
    return success;
  }

  Future<void> logout() async {
    await authService.logout();
    _setLoggedIn(false);
  }
}
