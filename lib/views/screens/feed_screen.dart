import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../models/ad.dart';
import '../../services/mock_service.dart';
import '../../viewmodels/feed_viewmodel.dart';
import '../widgets/sponsored_post_card.dart';
import '../widgets/post_card.dart';
import '../widgets/story_list.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  static const int _postsPerSponsored = 3; // Sponsored post after every N posts
  static const int _overlayEveryN = 5; // Overlay ad on every Nth post
  final List<Ad> _allAds = MockService.getMockAds();

  late final List<Ad> _sponsoredAds;
  late final List<Ad> _overlayAds;

  @override
  void initState() {
    super.initState();
    _sponsoredAds = _allAds.where((a) => a.type == AdType.sponsored).toList();
    _overlayAds = _allAds.where((a) => a.type == AdType.overlay).toList();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FeedViewModel>().fetchPosts();
    });
  }

  /// Returns the total item count including stories, posts, and sponsored posts
  int _getItemCount(int postCount) {
    if (postCount == 0) return 2; // Story list + empty state
    final sponsoredSlots = (postCount - 1) ~/ _postsPerSponsored;
    return 1 + postCount + sponsoredSlots;
  }

  /// Maps a list index to the correct item type
  _FeedItem _getItem(int index, int postCount) {
    if (index == 0) {
      return _FeedItem(type: _FeedItemType.stories);
    }

    if (postCount == 0) {
      return _FeedItem(type: _FeedItemType.empty);
    }

    // Adjust for the story list slot
    final adjustedIndex = index - 1;

    // Calculate which item this is
    final groupSize = _postsPerSponsored + 1; // posts + 1 sponsored
    final groupIndex = adjustedIndex ~/ groupSize;
    final positionInGroup = adjustedIndex % groupSize;

    if (positionInGroup < _postsPerSponsored) {
      // This is a post slot
      final postIndex = groupIndex * _postsPerSponsored + positionInGroup;
      if (postIndex < postCount) {
        // Check if this post should have an overlay ad
        Ad? overlayAd;
        if ((postIndex + 1) % _overlayEveryN == 0 && _overlayAds.isNotEmpty) {
          overlayAd =
              _overlayAds[(postIndex ~/ _overlayEveryN) % _overlayAds.length];
        }
        return _FeedItem(
          type: _FeedItemType.post,
          postIndex: postIndex,
          overlayAd: overlayAd,
        );
      }
    }

    // This is a sponsored post slot
    final adIndex = groupIndex % _sponsoredAds.length;
    return _FeedItem(type: _FeedItemType.sponsored, adIndex: adIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'fameme',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: -1,
          ),
        ),
        actions: [
          IconButton(icon: const Icon(LucideIcons.heart), onPressed: () {}),
          IconButton(
            icon: const Icon(LucideIcons.messageCircle),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<FeedViewModel>(
        builder: (context, viewModel, child) {
          // Loading state
          if (viewModel.isLoading && viewModel.posts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // Empty feed state
          if (!viewModel.isLoading && viewModel.posts.isEmpty) {
            return RefreshIndicator(
              onRefresh: viewModel.fetchPosts,
              child: ListView(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: StoryList(),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.5,
                    child: _buildEmptyFeedState(context),
                  ),
                ],
              ),
            );
          }

          final postCount = viewModel.posts.length;

          return RefreshIndicator(
            onRefresh: viewModel.fetchPosts,
            child: ListView.builder(
              itemCount: _getItemCount(postCount),
              itemBuilder: (context, index) {
                final item = _getItem(index, postCount);

                switch (item.type) {
                  case _FeedItemType.stories:
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: StoryList(),
                    );
                  case _FeedItemType.post:
                    final post = viewModel.posts[item.postIndex!];
                    return PostCard(
                      post: post,
                      onLike: () => viewModel.toggleLike(post.id),
                      overlayAd: item.overlayAd,
                    );
                  case _FeedItemType.sponsored:
                    return SponsoredPostCard(ad: _sponsoredAds[item.adIndex!]);
                  case _FeedItemType.empty:
                    return const SizedBox.shrink();
                }
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyFeedState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.rss, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'Your Feed is Empty',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Follow people or create your first post\nto get started!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(LucideIcons.plusCircle, size: 18),
              label: const Text('Create a Post'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _FeedItemType { stories, post, sponsored, empty }

class _FeedItem {
  final _FeedItemType type;
  final int? postIndex;
  final int? adIndex;
  final Ad? overlayAd;

  _FeedItem({required this.type, this.postIndex, this.adIndex, this.overlayAd});
}
