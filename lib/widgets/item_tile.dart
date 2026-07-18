import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/item.dart';
import '../screens/post_details_screen.dart';
import '../screens/login_screen.dart';

class ItemTile extends StatelessWidget {
  final int itemId;
  final int index;

  const ItemTile({super.key, required this.itemId, required this.index});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);

    return FutureBuilder<Item>(
      future: appState.apiService.getItem(itemId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const ListTile(title: Text('Loading...'));
        } else if (snapshot.hasError) {
          return const SizedBox.shrink();
        } else if (!snapshot.hasData || snapshot.data!.deleted || snapshot.data!.dead) {
          return const SizedBox.shrink();
        }

        final item = snapshot.data!;
        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PostDetailsScreen(item: item),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$index.', style: const TextStyle(color: Colors.grey, fontSize: 16)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black87),
                          ),
                          if (item.url.isNotEmpty)
                            Text(
                              Uri.tryParse(item.url)?.host ?? '',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Text(
                                '${item.score} points by ${item.by}',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: () async {
                                  if (!appState.isLoggedIn) {
                                    Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                                    return;
                                  }
                                  final messenger = ScaffoldMessenger.of(context);
                                  final success = await appState.actionService.upvote(item.id);
                                  messenger.showSnackBar(
                                    SnackBar(content: Text(success ? 'Upvoted!' : 'Failed to upvote')),
                                  );
                                },
                                child: const Icon(Icons.arrow_upward, size: 16, color: Colors.grey),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${item.descendants} comments',
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}
