import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/item_tile.dart';
import 'login_screen.dart';
import 'submit_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openLoginScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _openSubmitScreen(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SubmitScreen()),
    );
  }

  void _handleAddPressed(BuildContext context, AppState appState) {
    if (appState.isLoggedIn) {
      _openSubmitScreen(context);
      return;
    }

    _openLoginScreen(context);
  }

  Future<void> _handleAuthPressed(BuildContext context, AppState appState) async {
    if (appState.isLoggedIn) {
      final messenger = ScaffoldMessenger.of(context);
      await appState.logout();
      messenger.showSnackBar(
        const SnackBar(content: Text('Logged out successfully')),
      );
      return;
    }

    _openLoginScreen(context);
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hacker News', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _handleAddPressed(context, appState),
          ),
          IconButton(
            icon: Icon(appState.isLoggedIn ? Icons.logout : Icons.login),
            onPressed: () => _handleAuthPressed(context, appState),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: appState.fetchTopStories,
        child: appState.isLoadingStories
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                itemCount: appState.topStoryIds.length,
                itemBuilder: (context, index) {
                  final id = appState.topStoryIds[index];
                  return ItemTile(itemId: id, index: index + 1);
                },
              ),
      ),
    );
  }
}
