import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../services/firebase_service.dart';

class FeedViewModel extends ChangeNotifier {
  List<Post> _posts = [];
  bool _isLoading = false;

  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;

  Future<void> fetchPosts() async {
    _isLoading = true;
    notifyListeners();

    try {
      _posts = await FirebaseService.getFeedPosts();
      print('[Feed] Fetched ${_posts.length} posts');
    } catch (e, stackTrace) {
      print('[Feed] ERROR: Failed to fetch posts: $e');
      print('[Feed] StackTrace: $stackTrace');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> toggleLike(String postId) async {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final post = _posts[index];
    final wasLiked = post.isLiked;

    // Optimistic update
    post.isLiked = !post.isLiked;
    post.likesCount += post.isLiked ? 1 : -1;
    notifyListeners();

    try {
      await FirebaseService.toggleLike(postId, wasLiked);
      print('[Feed] Like toggled: postId=$postId, isLiked=${!wasLiked}');
    } catch (e, stackTrace) {
      print('[Feed] ERROR: Failed to toggle like: $e');
      print('[Feed] StackTrace: $stackTrace');
      // Revert on error
      post.isLiked = wasLiked;
      post.likesCount += wasLiked ? 1 : -1;
      notifyListeners();
    }
  }
}
