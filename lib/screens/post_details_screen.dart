import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../models/item.dart';
import 'login_screen.dart';

class PostDetailsScreen extends StatefulWidget {
  final Item item;

  const PostDetailsScreen({Key? key, required this.item}) : super(key: key);

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  WebViewController? _controller;
  int _currentIndex = 0;
  bool _isWebViewSupported = false;

  @override
  void initState() {
    super.initState();
    final url = widget.item.url.isNotEmpty 
        ? widget.item.url 
        : 'https://news.ycombinator.com/item?id=${widget.item.id}';

    try {
      if (defaultTargetPlatform == TargetPlatform.android || 
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS) {
        _isWebViewSupported = true;
        _controller = WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..loadRequest(Uri.parse(url));
      }
    } catch (e) {
      _isWebViewSupported = false;
    }
  }

  void _showCommentDialog(BuildContext context, int parentId) {
    final appState = Provider.of<AppState>(context, listen: false);
    if (!appState.isLoggedIn) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
      return;
    }

    final commentController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        bool isSubmitting = false;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Add Comment'),
              content: TextField(
                controller: commentController,
                maxLines: 4,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Type your comment here...',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                isSubmitting
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: () async {
                          setState(() { isSubmitting = true; });
                          final success = await appState.actionService.comment(parentId, commentController.text);
                          setState(() { isSubmitting = false; });
                          if (success) {
                            if (mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Comment added')));
                            }
                          } else {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to add comment')));
                            }
                          }
                        },
                        child: const Text('Submit'),
                      ),
              ],
            );
          }
        );
      },
    );
  }

  Widget _buildCommentsList() {
    if (widget.item.kids.isEmpty) {
      return const Center(child: Text('No comments yet.'));
    }

    return ListView.builder(
      itemCount: widget.item.kids.length,
      itemBuilder: (context, index) {
        return _CommentTile(commentId: widget.item.kids[index], depth: 0);
      },
    );
  }

  Widget _buildWebView() {
    if (_isWebViewSupported && _controller != null) {
      return WebViewWidget(controller: _controller!);
    } else {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.web_asset_off, size: 64, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                'WebView is not supported on this platform (${Theme.of(context).platform.name}).\nPlease run the app on an Android or iOS device/emulator to view the web content.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.comment),
            onPressed: () => _showCommentDialog(context, widget.item.id),
          )
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildWebView(),
          _buildCommentsList(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.article), label: 'Article'),
          BottomNavigationBarItem(icon: Icon(Icons.forum), label: 'Comments'),
        ],
      ),
    );
  }
}

class _CommentTile extends StatelessWidget {
  final int commentId;
  final int depth;

  const _CommentTile({Key? key, required this.commentId, required this.depth}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);

    return FutureBuilder<Item>(
      future: appState.apiService.getItem(commentId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Padding(padding: EdgeInsets.all(8.0), child: Text('Loading comment...'));
        final comment = snapshot.data!;
        if (comment.deleted || comment.dead) return const SizedBox.shrink();

        // Very basic HTML text stripping
        final text = comment.text.replaceAll(RegExp(r'<[^>]*>'), '').replaceAll('&quot;', '"').replaceAll('&#x27;', "'").replaceAll('&gt;', '>');

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 16.0 + (depth * 16.0), right: 16.0, top: 8.0, bottom: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(comment.by, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(text),
                ],
              ),
            ),
            const Divider(height: 1),
            ...comment.kids.map((kidId) => _CommentTile(commentId: kidId, depth: depth + 1)).toList(),
          ],
        );
      },
    );
  }
}
