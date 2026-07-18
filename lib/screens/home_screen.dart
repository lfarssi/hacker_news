import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../widgets/item_tile.dart';
import 'login_screen.dart';
import 'submit_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hacker News', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              if (appState.isLoggedIn) {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SubmitScreen()),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
          ),
          IconButton(
            icon: Icon(appState.isLoggedIn ? Icons.logout : Icons.login),
            onPressed: () {
              if (appState.isLoggedIn) {
                appState.logout();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Logged out successfully')),
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              }
            },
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
