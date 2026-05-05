import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../viewmodels/feed_viewmodel.dart';
import '../widgets/post_card.dart';
import '../widgets/story_list.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeedViewModel>().fetchPosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'fameme',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -1),
        ),
        actions: [
          IconButton(icon: const Icon(LucideIcons.heart), onPressed: () {}),
          IconButton(icon: const Icon(LucideIcons.messageCircle), onPressed: () {}),
        ],
      ),
      body: Consumer<FeedViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && viewModel.posts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: viewModel.fetchPosts,
            child: ListView.builder(
              itemCount: viewModel.posts.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: StoryList(),
                  );
                }
                final post = viewModel.posts[index - 1];
                return PostCard(
                  post: post,
                  onLike: () => viewModel.toggleLike(post.id),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
