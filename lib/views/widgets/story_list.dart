import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/story.dart';
import '../../services/firebase_service.dart';
import '../../services/mock_service.dart';
import '../screens/story_viewer_screen.dart';

class StoryList extends StatefulWidget {
  const StoryList({super.key});

  @override
  State<StoryList> createState() => _StoryListState();
}

class _StoryListState extends State<StoryList> {
  List<Story> _stories = [];
  bool _isLoading = true;
  String _profileImageUrl = '';

  @override
  void initState() {
    super.initState();
    _fetchProfileImage();
    _fetchStories();
  }

  Future<void> _fetchProfileImage() async {
    try {
      final userId = FirebaseService.currentUserId;
      if (userId == null) {
        _profileImageUrl = 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150';
        return;
      }
      final user = await FirebaseService.getUserById(userId);
      if (mounted && user != null) {
        setState(() {
          _profileImageUrl = user.profileImageUrl.isNotEmpty
              ? user.profileImageUrl
              : 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _profileImageUrl = 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=150';
        });
      }
    }
  }

  Future<void> _fetchStories() async {
    try {
      final stories = await FirebaseService.getStories();
      if (stories.isNotEmpty) {
        if (mounted) {
          setState(() {
            _stories = stories;
            _isLoading = false;
          });
        }
      } else {
        _loadMockStories();
      }
    } catch (e, stackTrace) {
      print('[StoryList] ERROR: Failed to fetch stories: $e');
      _loadMockStories();
    }
  }

  void _loadMockStories() {
    if (mounted) {
      setState(() {
        _stories = MockService.getMockStories();
        _isLoading = false;
      });
    }
  }

  void _openStory(BuildContext context, int index) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            StoryViewerScreen(stories: _stories, initialIndex: index),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100,
      child: _isLoading && _stories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _stories.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _buildStoryItem(
                    context,
                    'Your Story',
                    _profileImageUrl.isNotEmpty
                        ? _profileImageUrl
                        : 'https://via.placeholder.com/150',
                    isMe: true,
                    onTap: () {},
                  );
                }
                final story = _stories[index - 1];
                return _buildStoryItem(
                  context,
                  story.user.username,
                  story.user.profileImageUrl,
                  isViewed: story.isViewed,
                  onTap: () => _openStory(context, index - 1),
                );
              },
            ),
    );
  }

  Widget _buildStoryItem(
    BuildContext context,
    String username,
    String imageUrl, {
    bool isMe = false,
    bool isViewed = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: isMe
                    ? null
                    : isViewed
                    ? LinearGradient(
                        colors: [Colors.grey[400]!, Colors.grey[500]!],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : LinearGradient(
                        colors: [
                          Theme.of(context).colorScheme.primary,
                          Theme.of(context).colorScheme.secondary,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                border: isMe
                    ? Border.all(color: Colors.grey[300]!, width: 1.5)
                    : null,
              ),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: CachedNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: 72,
              child: Text(
                isMe ? 'You' : username,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  overflow: TextOverflow.ellipsis,
                  color: isViewed ? Colors.grey : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
