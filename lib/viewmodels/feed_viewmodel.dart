import 'package:flutter/foundation.dart';
import '../models/post.dart';
import '../services/mock_service.dart';

class FeedViewModel extends ChangeNotifier {
  List<Post> _posts = [];
  bool _isLoading = false;

  List<Post> get posts => _posts;
  bool get isLoading => _isLoading;

  Future<void> fetchPosts() async {
    _isLoading = true;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    _posts = MockService.getMockPosts();

    _isLoading = false;
    notifyListeners();
  }

  void toggleLike(String postId) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _posts[index];
      if (post.isLiked) {
        post.likesCount--;
      } else {
        post.likesCount++;
      }
      post.isLiked = !post.isLiked;
      notifyListeners();
    }
  }
}
