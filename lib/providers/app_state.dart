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
    _init();
  }

  Future<void> _init() async {
    _isLoggedIn = await authService.isLoggedIn();
    notifyListeners();
    await fetchTopStories();
  }

  Future<void> fetchTopStories() async {
    _isLoadingStories = true;
    notifyListeners();
    try {
      _topStoryIds = await apiService.getTopStories();
    } catch (e) {
      print(e);
    } finally {
      _isLoadingStories = false;
      notifyListeners();
    }
  }

  Future<bool> login(String username, String password) async {
    final success = await authService.login(username, password);
    if (success) {
      _isLoggedIn = true;
      notifyListeners();
    }
    return success;
  }

  Future<void> logout() async {
    await authService.logout();
    _isLoggedIn = false;
    notifyListeners();
  }
}
